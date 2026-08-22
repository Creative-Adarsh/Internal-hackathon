import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateMissingReportDto } from './dto/create-missing-report.dto';
import { UpdateMissingReportDto } from './dto/update-missing-report.dto';

@Injectable()
export class MissingReportsService {
  constructor(private prisma: PrismaService) {}

  private code() {
    return (
      'M-' +
      Date.now().toString(36).toUpperCase() +
      '-' +
      Math.floor(1000 + Math.random() * 9000)
    );
  }

  create(dto: CreateMissingReportDto, userId?: string) {
    const { last_seen_time, ...rest } = dto;
    return this.prisma.missing_reports.create({
      data: {
        ...rest,
        case_code: this.code(),
        reporter_user_id: userId,
        last_seen_time: last_seen_time ? new Date(last_seen_time) : undefined,
      } as any,
    });
  }

  findAll() {
    return this.prisma.missing_reports.findMany({
      orderBy: { created_at: 'desc' },
    });
  }

  async findOne(id: string) {
    const item = await this.prisma.missing_reports.findUnique({
      where: { id },
      include: { matches: true, family_members: true },
    });
    if (!item) throw new NotFoundException('Missing report not found');
    return item;
  }

  update(id: string, dto: UpdateMissingReportDto) {
    const { last_seen_time, ...rest } = dto as any;
    return this.prisma.missing_reports.update({
      where: { id },
      data: {
        ...rest,
        ...(last_seen_time ? { last_seen_time: new Date(last_seen_time) } : {}),
      },
    });
  }

  remove(id: string) {
    return this.prisma.missing_reports.delete({ where: { id } });
  }
}
