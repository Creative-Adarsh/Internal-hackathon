import { Module } from '@nestjs/common';
import { FoundReportsService } from './found-reports.service';
import { FoundReportsController } from './found-reports.controller';

@Module({
  controllers: [FoundReportsController],
  providers: [FoundReportsService],
})
export class FoundReportsModule {}
