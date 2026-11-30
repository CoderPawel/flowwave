import { Injectable } from '@nestjs/common';
import { ConsentRequiredError, ValidationError, type HealthImportSource } from '@flowwave/core';
import { ConsentService } from '../consent/consentService.js';
import { isUniqueViolation } from '../prisma/databaseErrors.js';
import { PrismaService } from '../prisma/prismaService.js';
import { requireUuid } from './ownership.js';

/**
 * Health Connect data sources: one per app that wrote data, plus the
 * aggregate source for buckets Health Connect combined (decision 0018).
 */
@Injectable()
export class HealthDataSourceRepository {
  constructor(
    private readonly prisma: PrismaService,
    private readonly consents: ConsentService,
  ) {}

  /**
   * Returns the ID of each source, creating missing ones. A source
   * disconnected by a consent withdrawal is connected again, which needs an
   * active Health Connect consent now.
   */
  async ensureHealthConnectSources(userId: string, sources: readonly HealthImportSource[]): Promise<Map<string, string>> {
    requireUuid('userId', userId);
    const ids = new Map<string, string>();
    if (sources.length === 0) return ids;
    const status = await this.consents.status(userId);
    const healthConnect = status.find((s) => s.type === 'health_data' && s.sourceId === 'health_connect');
    if (healthConnect?.status !== 'granted') throw new ConsentRequiredError('health_connect');
    for (const source of sources) {
      const row = await this.upsert(userId, source);
      if (row.kind !== 'health_connect') {
        throw new ValidationError('sources', `"${source.sourceKey}" is not a Health Connect source.`);
      }
      ids.set(source.sourceKey, row.id);
    }
    return ids;
  }

  private async upsert(userId: string, source: HealthImportSource): Promise<{ id: string; kind: string }> {
    const where = { userId_sourceKey: { userId, sourceKey: source.sourceKey } };
    try {
      return await this.prisma.healthDataSource.upsert({
        where,
        create: { userId, kind: 'health_connect', sourceKey: source.sourceKey, providerPackage: source.providerPackage },
        update: { deletedAtUtc: null },
        select: { id: true, kind: true },
      });
    } catch (error) {
      // Two uploads created the source at the same time; the other one won.
      if (!isUniqueViolation(error)) throw error;
      await this.prisma.healthDataSource.updateMany({ where: { userId, sourceKey: source.sourceKey }, data: { deletedAtUtc: null } });
      return this.prisma.healthDataSource.findUniqueOrThrow({ where, select: { id: true, kind: true } });
    }
  }
}
