import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsBoolean, IsIn, IsInt, IsOptional, IsString, MaxLength, Min, ValidateNested } from 'class-validator';
import {
  CAFFEINE_AMOUNTS,
  LIFE_EVENT_CHOICES,
  LIFE_EVENT_DURATION_MINUTES,
  LIFE_EVENT_TYPES,
  NOTE_MAX_CHARACTERS,
  type CaffeineAmount,
  type LifeEventType,
  type LifeEventWriteOutcome,
} from '@flowwave/core';
import { ZonedTimestampDto } from '../consent/consentDtos.js';

const OUTCOMES: readonly LifeEventWriteOutcome[] = ['created', 'updated', 'unchanged', 'superseded'];
// A coarse size limit only: the exact rule (280 characters after trimming) is
// applied by @flowwave/core, which counts emoji as one character.
const NOTE_MAX_RAW_LENGTH = 2000;
const { exercise, rest, focus, sleep } = LIFE_EVENT_DURATION_MINUTES;
const CHOICE_DESCRIPTION = [
  `meal: ${LIFE_EVENT_CHOICES.meal.join(', ')} (shown as light, normal, heavy)`,
  `caffeine: ${LIFE_EVENT_CHOICES.caffeine.join(', ')}`,
  `exercise: ${LIFE_EVENT_CHOICES.exercise.join(', ')} (hard is shown as intense)`,
  `rest: ${LIFE_EVENT_CHOICES.rest.join(', ')}`,
  'focus: null',
  'sleep: null',
].join('; ');

export class SaveLifeEventRequest {
  @ApiProperty({ minimum: 1, description: '1 when created on the phone, plus one for each saved change.' })
  @IsInt()
  @Min(1)
  readonly version!: number;

  @ApiProperty({ enum: LIFE_EVENT_TYPES, description: 'Never changes for an event.' })
  @IsIn(LIFE_EVENT_TYPES)
  readonly type!: LifeEventType;

  @ApiProperty({ type: ZonedTimestampDto, description: 'When it happened (meal, caffeine) or started. At most five minutes in the future.' })
  @ValidateNested()
  @Type(() => ZonedTimestampDto)
  readonly startAt!: ZonedTimestampDto;

  @ApiPropertyOptional({
    type: ZonedTimestampDto,
    nullable: true,
    description: `Exercise (${exercise.min}–${exercise.max} minutes after startAt) and rest (${rest.min}–${rest.max} minutes): required. Focus: null while running, then up to ${focus.max} minutes after startAt. Sleep: wake time, ${sleep.min}–${sleep.max} minutes after bedtime. Meal and caffeine: null.`,
  })
  @IsOptional()
  @ValidateNested()
  @Type(() => ZonedTimestampDto)
  readonly endAt?: ZonedTimestampDto | null;

  @ApiPropertyOptional({ type: String, nullable: true, description: CHOICE_DESCRIPTION })
  @IsOptional()
  @IsString()
  @MaxLength(32)
  readonly choice?: string | null;

  @ApiPropertyOptional({ enum: CAFFEINE_AMOUNTS, nullable: true, description: 'Caffeine only; null when left out.' })
  @IsOptional()
  @IsIn(CAFFEINE_AMOUNTS)
  readonly amount?: CaffeineAmount | null;

  @ApiPropertyOptional({
    type: String,
    nullable: true,
    description: `Trimmed; at most ${NOTE_MAX_CHARACTERS} characters. Empty means no note.`,
  })
  @IsOptional()
  @IsString()
  @MaxLength(NOTE_MAX_RAW_LENGTH)
  readonly note?: string | null;

  @ApiProperty({ description: 'true deletes the event; a later version with false restores it.' })
  @IsBoolean()
  readonly deleted!: boolean;
}

export class LifeEventResponse {
  @ApiProperty({ format: 'uuid' })
  readonly id!: string;

  @ApiProperty({ description: 'The version the server holds, which can be newer than the one sent.' })
  readonly version!: number;

  @ApiProperty({ enum: LIFE_EVENT_TYPES })
  readonly type!: LifeEventType;

  @ApiProperty({ type: ZonedTimestampDto })
  readonly startAt!: ZonedTimestampDto;

  @ApiProperty({ type: ZonedTimestampDto, nullable: true })
  readonly endAt!: ZonedTimestampDto | null;

  @ApiProperty({ type: String, nullable: true })
  readonly choice!: string | null;

  @ApiProperty({ enum: CAFFEINE_AMOUNTS, nullable: true })
  readonly amount!: CaffeineAmount | null;

  @ApiProperty({ type: String, nullable: true })
  readonly note!: string | null;

  @ApiProperty()
  readonly deleted!: boolean;
}

export class SaveLifeEventResponse {
  @ApiProperty({ type: LifeEventResponse })
  readonly event!: LifeEventResponse;

  @ApiProperty({
    enum: OUTCOMES,
    description:
      'created or updated: saved. unchanged: this version was already saved. superseded: the server holds a newer version.',
  })
  readonly outcome!: LifeEventWriteOutcome;
}
