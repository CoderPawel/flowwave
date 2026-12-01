import { Module } from '@nestjs/common';
import { ImportedRecordsModule } from '../importedRecords/importedRecordsModule.js';
import { DeviceUsageController } from './deviceUsageController.js';
import { DeviceUsageService } from './deviceUsageService.js';

@Module({
  imports: [ImportedRecordsModule],
  controllers: [DeviceUsageController],
  providers: [DeviceUsageService],
})
export class DeviceUsageModule {}
