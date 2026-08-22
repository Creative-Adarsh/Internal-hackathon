import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateFamilyMemberDto } from './dto/create-family-member.dto';
import { UpdateFamilyMemberDto } from './dto/update-family-member.dto';

@Injectable()
export class FamilyMembersService {
  constructor(private prisma: PrismaService) {}

  create(dto: CreateFamilyMemberDto) {
    return this.prisma.family_members.create({ data: dto as any });
  }

  findAll(familyId?: string) {
    return this.prisma.family_members.findMany({
      where: familyId ? { family_id: familyId } : undefined,
      orderBy: { created_at: 'desc' },
    });
  }

  async findOne(id: string) {
    const item = await this.prisma.family_members.findUnique({
      where: { id },
    });
    if (!item) throw new NotFoundException('Family member not found');
    return item;
  }

  update(id: string, dto: UpdateFamilyMemberDto) {
    return this.prisma.family_members.update({
      where: { id },
      data: dto as any,
    });
  }

  remove(id: string) {
    return this.prisma.family_members.delete({ where: { id } });
  }
}
