import { Body, Controller, HttpStatus, Param, Put, Res } from '@nestjs/common';
import { ApiBearerAuth, ApiCreatedResponse, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentAuth } from '../auth/authGuard.js';
import type { AuthContext } from '../auth/authService.js';
import { SaveCheckInRequest, SaveCheckInResponse } from './checkInDtos.js';
import { CheckInService, type SavedCheckIn } from './checkInService.js';

interface StatusSetter {
  status(code: number): unknown;
}

function checkInResponse(checkIn: SavedCheckIn): SaveCheckInResponse['checkIn'] {
  return { id: checkIn.id, version: checkIn.version, recordedAt: checkIn.recordedAt, ...checkIn.values };
}

@ApiTags('check-ins')
@ApiBearerAuth()
@Controller('check-ins')
export class CheckInController {
  constructor(private readonly checkIns: CheckInService) {}

  @Put(':id')
  @ApiOperation({
    summary:
      'Save a self check-in (energy, focus, overload; optional mood, sleepiness, stress, note). The ID and version come from the phone; sending a version again is safe.',
  })
  @ApiCreatedResponse({ type: SaveCheckInResponse, description: 'Created.' })
  @ApiOkResponse({ type: SaveCheckInResponse, description: 'Updated, already saved, or superseded by a newer version.' })
  async save(
    @CurrentAuth() auth: AuthContext,
    @Param('id') id: string,
    @Body() body: SaveCheckInRequest,
    @Res({ passthrough: true }) response: StatusSetter,
  ): Promise<SaveCheckInResponse> {
    const result = await this.checkIns.save(auth.userId, id, body);
    response.status(result.outcome === 'created' ? HttpStatus.CREATED : HttpStatus.OK);
    return { checkIn: checkInResponse(result.checkIn), outcome: result.outcome };
  }
}
