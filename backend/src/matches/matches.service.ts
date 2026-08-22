import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateMatchDto } from './dto/create-match.dto';
import { UpdateMatchDto } from './dto/update-match.dto';

@Injectable()
export class MatchesService {
  constructor(private prisma: PrismaService) {}

  create(dto: CreateMatchDto) {
    return this.prisma.matches.create({ data: dto as any });
  }

  findAll() {
    return this.prisma.matches.findMany({
      orderBy: { created_at: 'desc' },
      include: { missing_reports: true, found_reports: true },
    });
  }

  async findOne(id: string) {
    const item = await this.prisma.matches.findUnique({
      where: { id },
      include: { missing_reports: true, found_reports: true },
    });
    if (!item) throw new NotFoundException('Match not found');
    return item;
  }

  update(id: string, dto: UpdateMatchDto, verifierId?: string) {
    const data: any = { ...dto };
    if (dto.status === 'verified' || dto.status === 'rejected') {
      data.verified_by = verifierId;
      data.verified_at = new Date();
    }
    return this.prisma.matches.update({ where: { id }, data });
  }

  remove(id: string) {
    return this.prisma.matches.delete({ where: { id } });
  }
}
