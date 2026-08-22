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
import { CentresService } from './centres.service';
import { CreateCentreDto } from './dto/create-centre.dto';
import { UpdateCentreDto } from './dto/update-centre.dto';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '../auth/roles.guard';
import { Roles } from '../auth/roles.decorator';

@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('centres')
export class CentresController {
  constructor(private readonly service: CentresService) {}

  @Post()
  @Roles('lost_found', 'admin')
  create(@Body() dto: CreateCentreDto) {
    return this.service.create(dto);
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
  @Roles('lost_found', 'admin')
  update(@Param('id') id: string, @Body() dto: UpdateCentreDto) {
    return this.service.update(id, dto);
  }

  @Delete(':id')
  @Roles('lost_found', 'admin')
  remove(@Param('id') id: string) {
    return this.service.remove(id);
  }
}
