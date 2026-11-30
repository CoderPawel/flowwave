import { Body, Controller, HttpStatus, Param, Put, Res } from '@nestjs/common';
import { ApiBearerAuth, ApiCreatedResponse, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentAuth } from '../auth/authGuard.js';
import type { AuthContext } from '../auth/authService.js';
import { SaveLifeEventRequest, SaveLifeEventResponse } from './lifeEventDtos.js';
import { LifeEventService } from './lifeEventService.js';

interface StatusSetter {
  status(code: number): unknown;
}

@ApiTags('life-events')
@ApiBearerAuth()
@Controller('life-events')
export class LifeEventController {
  constructor(private readonly events: LifeEventService) {}

  @Put(':id')
  @ApiOperation({
    summary:
      'Save a lifestyle event (meal, caffeine, exercise, rest, focus session, sleep entered by hand). The ID and version come from the phone; sending a version again is safe. A version with deleted=true deletes the event.',
  })
  @ApiCreatedResponse({ type: SaveLifeEventResponse, description: 'Created.' })
  @ApiOkResponse({ type: SaveLifeEventResponse, description: 'Updated, already saved, or superseded by a newer version.' })
  async save(
    @CurrentAuth() auth: AuthContext,
    @Param('id') id: string,
    @Body() body: SaveLifeEventRequest,
    @Res({ passthrough: true }) response: StatusSetter,
  ): Promise<SaveLifeEventResponse> {
    const result = await this.events.save(auth.userId, id, body);
    response.status(result.outcome === 'created' ? HttpStatus.CREATED : HttpStatus.OK);
    return result;
  }
}
