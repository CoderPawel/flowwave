import { Module } from '@nestjs/common';
import { ImportedRecordsModule } from '../importedRecords/importedRecordsModule.js';
import { HealthImportController } from './healthImportController.js';
import { HealthImportService } from './healthImportService.js';

@Module({
  imports: [ImportedRecordsModule],
  controllers: [HealthImportController],
  providers: [HealthImportService],
})
export class HealthImportModule {}
