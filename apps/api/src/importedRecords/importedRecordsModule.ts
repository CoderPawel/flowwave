import { Module } from '@nestjs/common';
import { ConsentModule } from '../consent/consentModule.js';
import { ActivitySessionRepository } from './activitySessionRepository.js';
import { DeviceUsageBucketRepository } from './deviceUsageBucketRepository.js';
import { HealthDataSourceRepository } from './healthDataSourceRepository.js';
import { HealthSampleRepository } from './healthSampleRepository.js';
import { SleepSessionRepository } from './sleepSessionRepository.js';

const REPOSITORIES = [
  HealthSampleRepository,
  SleepSessionRepository,
  ActivitySessionRepository,
  HealthDataSourceRepository,
  DeviceUsageBucketRepository,
];

@Module({
  imports: [ConsentModule],
  providers: REPOSITORIES,
  exports: REPOSITORIES,
})
export class ImportedRecordsModule {}
