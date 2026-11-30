import { Injectable } from '@nestjs/common';
import {
  assertNoForbiddenFields,
  DEVICE_USAGE_CATEGORIES,
  isMissingReason,
  ValidationError,
  type DeviceUsageCategory,
  type MissingReason,
  type ZonedTimestamp,
} from '@flowwave/core';
import { ConsentService } from '../consent/consentService.js';
import { PrismaService } from '../prisma/prismaService.js';
import { importIdempotently, type ImportResult } from './idempotentImport.js';
import { requireActiveDevice, requireUuid } from './ownership.js';
import { requireDate, requireNonBlank, zonedColumns } from './zonedColumns.js';

/** Categories FlowWave stores (decision 0019). Package names are mapped to these on the phone and discarded. */
export const USAGE_CATEGORIES = DEVICE_USAGE_CATEGORIES;
export type UsageCategory = DeviceUsageCategory;

export type DeviceUsageMetrics =
  | {
      readonly status: 'present';
      readonly screenOnSeconds: number;
      readonly unlockCount: number;
      readonly appSwitchCount: number;
      readonly categorySeconds: Readonly<Record<UsageCategory, number>>;
    }
  | { readonly status: 'missing'; readonly reason: MissingReason };

export interface DeviceUsageBucketImport {
  readonly deviceId: string;
  /** Start of the 30-minute bucket, aligned to :00 or :30 UTC. */
  readonly bucketStart: ZonedTimestamp;
  readonly metrics: DeviceUsageMetrics;
  readonly sourceUpdatedAt: Date;
  readonly idempotencyKey: string;
}

@Injectable()
export class DeviceUsageBucketRepository {
  constructor(
    private readonly prisma: PrismaService,
    private readonly consents: ConsentService,
  ) {}

  async importBucket(userId: string, bucket: DeviceUsageBucketImport): Promise<ImportResult> {
    assertNoForbiddenFields(bucket);
    requireUuid('userId', userId);
    await requireActiveDevice(this.prisma, userId, bucket.deviceId);
    await this.consents.assertDeviceUsageConsent(userId);

    const bucketStart = zonedColumns('bucketStart', bucket.bucketStart);
    const idempotencyKey = requireNonBlank('idempotencyKey', bucket.idempotencyKey);
    const sourceUpdatedAtUtc = requireDate('sourceUpdatedAt', bucket.sourceUpdatedAt);

    const content = {
      deviceId: bucket.deviceId,
      bucketStartAtUtc: bucketStart.atUtc,
      bucketStartTimeZone: bucketStart.timeZone,
      bucketStartUtcOffsetMinutes: bucketStart.utcOffsetMinutes,
      ...metricColumns(bucket.metrics),
    };

    return importIdempotently({
      idempotencyKey,
      sourceUpdatedAt: sourceUpdatedAtUtc,
      content,
      insert: async (id) =>
        (
          await this.prisma.deviceUsageBucket.createMany({
            data: [{ id, userId, ...content, sourceUpdatedAtUtc, idempotencyKey }],
            skipDuplicates: true,
          })
        ).count,
      findExisting: () =>
        this.prisma.deviceUsageBucket.findFirst({
          where: {
            userId,
            OR: [{ idempotencyKey }, { deviceId: bucket.deviceId, bucketStartAtUtc: bucketStart.atUtc }],
          },
        }),
      updateIfOlder: async (id) =>
        (
          await this.prisma.deviceUsageBucket.updateMany({
            where: { id, userId, sourceUpdatedAtUtc: { lt: sourceUpdatedAtUtc } },
            data: { ...content, sourceUpdatedAtUtc },
          })
        ).count,
    });
  }
}

function metricColumns(metrics: DeviceUsageMetrics) {
  if (metrics.status === 'missing') {
    if (!isMissingReason(metrics.reason)) {
      throw new ValidationError('metrics.reason', 'Unknown missing reason.');
    }
    return {
      missingReason: metrics.reason,
      screenOnSeconds: null,
      unlockCount: null,
      appSwitchCount: null,
      ...categoryColumns(null),
    };
  }
  const unknown = Object.keys(metrics.categorySeconds).filter(
    (category) => !(USAGE_CATEGORIES as readonly string[]).includes(category),
  );
  if (unknown.length > 0) {
    // Key names are not echoed: an unmapped key could be an app package name.
    throw new ValidationError('metrics.categorySeconds', `${unknown.length} unknown category key(s).`);
  }
  const seconds = metrics.categorySeconds;
  return {
    missingReason: null,
    screenOnSeconds: metrics.screenOnSeconds,
    unlockCount: metrics.unlockCount,
    appSwitchCount: metrics.appSwitchCount,
    ...categoryColumns(seconds),
  };
}

function categoryColumns(seconds: Readonly<Record<UsageCategory, number>> | null) {
  const value = (category: UsageCategory): number | null => {
    if (seconds === null) return null;
    const raw = seconds[category];
    if (typeof raw !== 'number') throw new ValidationError(`metrics.categorySeconds.${category}`, 'Required.');
    return raw;
  };
  return {
    workSeconds: value('work'),
    communicationSeconds: value('communication'),
    socialSeconds: value('social'),
    videoSeconds: value('video'),
    gamesSeconds: value('games'),
    browserSeconds: value('browser'),
    productivitySeconds: value('productivity'),
    healthSeconds: value('health'),
    navigationSeconds: value('navigation'),
    otherSeconds: value('other'),
  };
}
