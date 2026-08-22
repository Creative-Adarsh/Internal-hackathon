import { Injectable } from '@nestjs/common';
import { CreateMissingReportDto } from './dto/create-missing-report.dto';
import { UpdateMissingReportDto } from './dto/update-missing-report.dto';

@Injectable()
export class MissingReportsService {
  create(createMissingReportDto: CreateMissingReportDto) {
    return 'This action adds a new missingReport';
  }

  findAll() {
    return `This action returns all missingReports`;
  }

  findOne(id: number) {
    return `This action returns a #${id} missingReport`;
  }

  update(id: number, updateMissingReportDto: UpdateMissingReportDto) {
    return `This action updates a #${id} missingReport`;
  }

  remove(id: number) {
    return `This action removes a #${id} missingReport`;
  }
}
