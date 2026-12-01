import { Body, Controller, HttpCode, HttpStatus, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentAuth } from '../auth/authGuard.js';
import type { AuthContext } from '../auth/authService.js';
import { DeviceUsageBatchRequest, DeviceUsageBatchResponse } from './deviceUsageDtos.js';
import { DeviceUsageService } from './deviceUsageService.js';

@ApiTags('device-usage')
@ApiBearerAuth()
@Controller('device-usage')
export class DeviceUsageController {
  constructor(private readonly usage: DeviceUsageService) {}

  @Post()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Upload 30-minute device usage buckets measured by the signed-in phone (decision 0019): screen-active seconds, unlocks, app switches and seconds per broad category. Never app names. Sending a batch again is safe; a later computation of a bucket replaces an earlier one. Each bucket gets its own result. Needs an active device_usage consent.',
  })
  @ApiOkResponse({ type: DeviceUsageBatchResponse })
  importBatch(@CurrentAuth() auth: AuthContext, @Body() body: DeviceUsageBatchRequest): Promise<DeviceUsageBatchResponse> {
    return this.usage.importBatch(auth.userId, auth.deviceId, body);
  }
}
