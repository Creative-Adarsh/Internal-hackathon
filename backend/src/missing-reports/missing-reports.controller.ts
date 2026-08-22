import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { MissingReportsService } from './missing-reports.service';
import { CreateMissingReportDto } from './dto/create-missing-report.dto';
import { UpdateMissingReportDto } from './dto/update-missing-report.dto';

@Controller('missing-reports')
export class MissingReportsController {
  constructor(private readonly missingReportsService: MissingReportsService) {}

  @Post()
  create(@Body() createMissingReportDto: CreateMissingReportDto) {
    return this.missingReportsService.create(createMissingReportDto);
  }

  @Get()
  findAll() {
    return this.missingReportsService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.missingReportsService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateMissingReportDto: UpdateMissingReportDto) {
    return this.missingReportsService.update(+id, updateMissingReportDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.missingReportsService.remove(+id);
  }
}
