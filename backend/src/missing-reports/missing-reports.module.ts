import { Module } from '@nestjs/common';
import { MissingReportsService } from './missing-reports.service';
import { MissingReportsController } from './missing-reports.controller';

@Module({
  controllers: [MissingReportsController],
  providers: [MissingReportsService],
})
export class MissingReportsModule {}
