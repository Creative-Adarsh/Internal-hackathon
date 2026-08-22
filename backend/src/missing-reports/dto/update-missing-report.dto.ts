import { PartialType } from '@nestjs/mapped-types';
import { CreateMissingReportDto } from './create-missing-report.dto';

export class UpdateMissingReportDto extends PartialType(CreateMissingReportDto) {}
