import { PartialType } from '@nestjs/mapped-types';
import { CreateFoundReportDto } from './create-found-report.dto';

export class UpdateFoundReportDto extends PartialType(CreateFoundReportDto) {}
