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
import { FamilyMembersService } from './family-members.service';
import { CreateFamilyMemberDto } from './dto/create-family-member.dto';
import { UpdateFamilyMemberDto } from './dto/update-family-member.dto';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '../auth/current-user.decorator';

@UseGuards(JwtAuthGuard)
@Controller('family-members')
export class FamilyMembersController {
  constructor(private readonly service: FamilyMembersService) {}

  @Post()
  create(@Body() dto: CreateFamilyMemberDto) {
    return this.service.create(dto);
  }

  @Post('add')
  addMember(@CurrentUser('userId') userId: string, @Body() dto: CreateFamilyMemberDto) {
    return this.service.addMember(userId, dto);
  }

  @Post('batch')
  batchCreate(@CurrentUser('userId') userId: string, @Body() dtos: CreateFamilyMemberDto[]) {
    return this.service.batchCreate(userId, dtos);
  }

  @Get()
  findAll(@Query('family_id') familyId?: string) {
    return this.service.findAll(familyId);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.service.findOne(id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() dto: UpdateFamilyMemberDto) {
    return this.service.update(id, dto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.service.remove(id);
  }
}
