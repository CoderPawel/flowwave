import { Module } from '@nestjs/common';
import { CheckInController } from './checkInController.js';
import { CheckInService } from './checkInService.js';

@Module({
  controllers: [CheckInController],
  providers: [CheckInService],
  exports: [CheckInService],
})
export class CheckInModule {}
