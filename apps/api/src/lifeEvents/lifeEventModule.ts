import { Module } from '@nestjs/common';
import { LifeEventController } from './lifeEventController.js';
import { LifeEventService } from './lifeEventService.js';

@Module({
  controllers: [LifeEventController],
  providers: [LifeEventService],
})
export class LifeEventModule {}
