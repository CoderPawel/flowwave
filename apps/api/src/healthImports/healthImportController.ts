import { Body, Controller, HttpCode, HttpStatus, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentAuth } from '../auth/authGuard.js';
import type { AuthContext } from '../auth/authService.js';
import { HealthImportBatchRequest, HealthImportBatchResponse } from './healthImportDtos.js';
import { HealthImportService } from './healthImportService.js';

@ApiTags('health-imports')
@ApiBearerAuth()
@Controller('health-imports')
export class HealthImportController {
  constructor(private readonly imports: HealthImportService) {}

  @Post()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Upload records the phone read from Health Connect (decision 0018). Sending a batch again is safe. Each record gets its own result, so an invalid record does not block the others. Needs an active Health Connect consent; each record also needs the consent scope of its kind.',
  })
  @ApiOkResponse({ type: HealthImportBatchResponse })
  importBatch(@CurrentAuth() auth: AuthContext, @Body() body: HealthImportBatchRequest): Promise<HealthImportBatchResponse> {
    return this.imports.importBatch(auth.userId, body);
  }
}
