import { Injectable } from '@nestjs/common';
import { CreateFoundReportDto } from './dto/create-found-report.dto';
import { UpdateFoundReportDto } from './dto/update-found-report.dto';

@Injectable()
export class FoundReportsService {
  create(createFoundReportDto: CreateFoundReportDto) {
    return 'This action adds a new foundReport';
  }

  findAll() {
    return `This action returns all foundReports`;
  }

  findOne(id: number) {
    return `This action returns a #${id} foundReport`;
  }

  update(id: number, updateFoundReportDto: UpdateFoundReportDto) {
    return `This action updates a #${id} foundReport`;
  }

  remove(id: number) {
    return `This action removes a #${id} foundReport`;
  }
}
