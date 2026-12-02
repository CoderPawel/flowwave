import { Module } from '@nestjs/common';
import { CheckInModule } from '../checkIns/checkInModule.js';
import { ConsentModule } from '../consent/consentModule.js';
import { LifeEventModule } from '../lifeEvents/lifeEventModule.js';
import { SyncBatchController } from './syncBatchController.js';
import { SyncBatchService } from './syncBatchService.js';

@Module({
  imports: [ConsentModule, CheckInModule, LifeEventModule],
  controllers: [SyncBatchController],
  providers: [SyncBatchService],
})
export class SyncBatchModule {}
