import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Delete,
  UseGuards,
} from '@nestjs/common';
import { MissingReportsService } from './missing-reports.service';
import { CreateMissingReportDto } from './dto/create-missing-report.dto';
import { UpdateMissingReportDto } from './dto/update-missing-report.dto';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '../auth/current-user.decorator';

@UseGuards(JwtAuthGuard)
@Controller('missing-reports')
export class MissingReportsController {
  constructor(private readonly service: MissingReportsService) {}

  @Post()
  create(
    @Body() dto: CreateMissingReportDto,
    @CurrentUser('userId') userId: string,
  ) {
    return this.service.create(dto, userId);
  }

  @Get()
  findAll() {
    return this.service.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.service.findOne(id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() dto: UpdateMissingReportDto) {
    return this.service.update(id, dto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.service.remove(id);
  }
}
