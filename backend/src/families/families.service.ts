import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateFamilyDto } from './dto/create-family.dto';
import { UpdateFamilyDto } from './dto/update-family.dto';

@Injectable()
export class FamiliesService {
  constructor(private prisma: PrismaService) {}

  create(dto: CreateFamilyDto, userId: string) {
    return this.prisma.families.create({
      data: { family_name: dto.family_name, head_user_id: userId },
    });
  }

  findAll(userId?: string) {
    return this.prisma.families.findMany({
      where: userId ? { head_user_id: userId } : undefined,
      orderBy: { created_at: 'desc' },
      include: { family_members: true },
    });
  }

  async findOne(id: string) {
    const item = await this.prisma.families.findUnique({
      where: { id },
      include: { family_members: true },
    });
    if (!item) throw new NotFoundException('Family not found');
    return item;
  }

  update(id: string, dto: UpdateFamilyDto) {
    return this.prisma.families.update({ where: { id }, data: dto as any });
  }

  async updateProfile(userId: string, dto: UpdateFamilyDto) {
    const family = await this.prisma.families.findFirst({
      where: { head_user_id: userId },
    });
    if (!family) throw new NotFoundException('Family not found');
    return this.prisma.families.update({
      where: { id: family.id },
      data: dto as any,
    });
  }

  remove(id: string) {
    return this.prisma.families.delete({ where: { id } });
  }
}
