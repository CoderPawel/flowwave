import { Body, Controller, HttpCode, HttpStatus, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentAuth } from '../auth/authGuard.js';
import type { AuthContext } from '../auth/authService.js';
import { SyncBatchRequest, SyncBatchResponse } from './syncBatchDtos.js';
import { SyncBatchService } from './syncBatchService.js';

@ApiTags('sync')
@ApiBearerAuth()
@Controller('sync')
export class SyncBatchController {
  constructor(private readonly batches: SyncBatchService) {}

  @Post('batch')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Apply up to 100 queued phone operations (consent decisions, check-ins, lifestyle events) in order (decision 0021). Each is applied like its single endpoint and gets its own result; sending a batch again is safe. Bodies larger than 8 KB may be sent with Content-Encoding: gzip; the 100 KB limit applies after inflating.',
  })
  @ApiOkResponse({ type: SyncBatchResponse })
  apply(@CurrentAuth() auth: AuthContext, @Body() body: SyncBatchRequest): Promise<SyncBatchResponse> {
    return this.batches.apply(auth.userId, body);
  }
}
