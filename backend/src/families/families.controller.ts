import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Delete,
  Query,
  UseGuards,
} from '@nestjs/common';
import { FamiliesService } from './families.service';
import { CreateFamilyDto } from './dto/create-family.dto';
import { UpdateFamilyDto } from './dto/update-family.dto';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '../auth/current-user.decorator';

@UseGuards(JwtAuthGuard)
@Controller('families')
export class FamiliesController {
  constructor(private readonly service: FamiliesService) {}

  @Post()
  create(@Body() dto: CreateFamilyDto, @CurrentUser('userId') userId: string) {
    return this.service.create(dto, userId);
  }

  @Get('my-family')
  getMyFamily(@CurrentUser('userId') userId: string) {
    return this.service.getMyFamily(userId);
  }

  @Get()
  findAll(@Query('mine') mine: string, @CurrentUser('userId') userId: string) {
    return this.service.findAll(mine === 'true' ? userId : undefined);
  }

  @Patch('profile')
  updateProfile(@CurrentUser('userId') userId: string, @Body() dto: UpdateFamilyDto) {
    return this.service.updateProfile(userId, dto);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.service.findOne(id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() dto: UpdateFamilyDto) {
    return this.service.update(id, dto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.service.remove(id);
  }
}
