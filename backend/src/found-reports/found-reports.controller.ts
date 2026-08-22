import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { FoundReportsService } from './found-reports.service';
import { CreateFoundReportDto } from './dto/create-found-report.dto';
import { UpdateFoundReportDto } from './dto/update-found-report.dto';

@Controller('found-reports')
export class FoundReportsController {
  constructor(private readonly foundReportsService: FoundReportsService) {}

  @Post()
  create(@Body() createFoundReportDto: CreateFoundReportDto) {
    return this.foundReportsService.create(createFoundReportDto);
  }

  @Get()
  findAll() {
    return this.foundReportsService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.foundReportsService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateFoundReportDto: UpdateFoundReportDto) {
    return this.foundReportsService.update(+id, updateFoundReportDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.foundReportsService.remove(+id);
  }
}
