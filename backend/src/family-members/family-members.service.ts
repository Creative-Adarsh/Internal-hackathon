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

  async addMember(userId: string, dto: CreateFamilyMemberDto) {
    const family = await this.prisma.families.findFirst({
      where: { head_user_id: userId },
      include: { family_members: true },
    });
    if (!family) throw new NotFoundException('Family not found for this user');

    const baseCode = family.family_code || 'XXXX';
    const nextIndex = family.family_members.length + 2; // head is 01
    const memberCode = `${baseCode}-${nextIndex.toString().padStart(2, '0')}`;

    return this.prisma.family_members.create({
      data: {
        family_id: family.id,
        full_name: dto.full_name,
        age: dto.age,
        gender: (dto.gender as any) || undefined,
        photo_url: dto.photo_url,
        phone: dto.phone,
        relationship: dto.relationship,
        member_code: memberCode,
      },
    });
  }

  async batchCreate(userId: string, dtos: CreateFamilyMemberDto[]) {
    if (!dtos || dtos.length === 0) return { count: 0 };
    // 1. Get the family belonging to this user
    const family = await this.prisma.families.findFirst({
      where: { head_user_id: userId },
      include: { family_members: true },
    });
    if (!family) throw new NotFoundException('Family not found for this user');

    const baseCode = family.family_code || 'XXXX';
    let nextIndex = family.family_members.length + 2; // head is 01, members start at 02

    const membersToCreate = dtos.map((dto) => {
      const memberCode = `${baseCode}-${nextIndex.toString().padStart(2, '0')}`;
      nextIndex++;
      return {
        ...dto,
        family_id: family.id,
        member_code: memberCode,
      };
    });

    return this.prisma.family_members.createMany({
      data: membersToCreate as any,
    });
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
