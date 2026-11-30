import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsInt, IsOptional, IsString, Max, MaxLength, Min, ValidateNested } from 'class-validator';
import { CHECK_IN_NOTE_MAX_CHARACTERS, CHECK_IN_SCALES, type CheckInWriteOutcome } from '@flowwave/core';
import { ZonedTimestampDto } from '../consent/consentDtos.js';

const OUTCOMES: readonly CheckInWriteOutcome[] = ['created', 'updated', 'unchanged', 'superseded'];
// A coarse size limit only: the exact rule (280 characters after trimming) is
// applied by @flowwave/core, which counts emoji as one character.
const NOTE_MAX_RAW_LENGTH = 2000;

const { energy, focus, overload, mood, sleepiness, stress } = CHECK_IN_SCALES;

export class SaveCheckInRequest {
  @ApiProperty({ minimum: 1, description: '1 when created on the phone, plus one for each saved edit.' })
  @IsInt()
  @Min(1)
  readonly version!: number;

  @ApiProperty({ type: ZonedTimestampDto, description: 'When the check-in was first saved. Never changes.' })
  @ValidateNested()
  @Type(() => ZonedTimestampDto)
  readonly recordedAt!: ZonedTimestampDto;

  @ApiProperty({ type: ZonedTimestampDto, description: 'When this version was saved; at most 15 minutes after recordedAt.' })
  @ValidateNested()
  @Type(() => ZonedTimestampDto)
  readonly changedAt!: ZonedTimestampDto;

  @ApiProperty({ minimum: energy.min, maximum: energy.max })
  @IsInt()
  @Min(energy.min)
  @Max(energy.max)
  readonly energy!: number;

  @ApiProperty({ minimum: focus.min, maximum: focus.max })
  @IsInt()
  @Min(focus.min)
  @Max(focus.max)
  readonly focus!: number;

  @ApiProperty({ minimum: overload.min, maximum: overload.max })
  @IsInt()
  @Min(overload.min)
  @Max(overload.max)
  readonly overload!: number;

  @ApiPropertyOptional({ type: Number, nullable: true, minimum: mood.min, maximum: mood.max, description: 'null: skipped.' })
  @IsOptional()
  @IsInt()
  @Min(mood.min)
  @Max(mood.max)
  readonly mood?: number | null;

  @ApiPropertyOptional({
    type: Number,
    nullable: true,
    minimum: sleepiness.min,
    maximum: sleepiness.max,
    description: 'null: skipped.',
  })
  @IsOptional()
  @IsInt()
  @Min(sleepiness.min)
  @Max(sleepiness.max)
  readonly sleepiness?: number | null;

  @ApiPropertyOptional({ type: Number, nullable: true, minimum: stress.min, maximum: stress.max, description: 'null: skipped.' })
  @IsOptional()
  @IsInt()
  @Min(stress.min)
  @Max(stress.max)
  readonly stress?: number | null;

  @ApiPropertyOptional({
    type: String,
    nullable: true,
    description: `Trimmed; at most ${CHECK_IN_NOTE_MAX_CHARACTERS} characters. Empty means no note.`,
  })
  @IsOptional()
  @IsString()
  @MaxLength(NOTE_MAX_RAW_LENGTH)
  readonly note?: string | null;
}

export class CheckInResponse {
  @ApiProperty({ format: 'uuid' })
  readonly id!: string;

  @ApiProperty({ description: 'The version the server holds, which can be newer than the one sent.' })
  readonly version!: number;

  @ApiProperty({ type: ZonedTimestampDto })
  readonly recordedAt!: ZonedTimestampDto;

  @ApiProperty()
  readonly energy!: number;

  @ApiProperty()
  readonly focus!: number;

  @ApiProperty()
  readonly overload!: number;

  @ApiProperty({ type: Number, nullable: true })
  readonly mood!: number | null;

  @ApiProperty({ type: Number, nullable: true })
  readonly sleepiness!: number | null;

  @ApiProperty({ type: Number, nullable: true })
  readonly stress!: number | null;

  @ApiProperty({ type: String, nullable: true })
  readonly note!: string | null;
}

export class SaveCheckInResponse {
  @ApiProperty({ type: CheckInResponse })
  readonly checkIn!: CheckInResponse;

  @ApiProperty({
    enum: OUTCOMES,
    description:
      'created or updated: saved. unchanged: this version was already saved. superseded: the server holds a newer version.',
  })
  readonly outcome!: CheckInWriteOutcome;
}
