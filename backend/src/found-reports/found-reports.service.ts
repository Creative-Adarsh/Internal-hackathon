import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateFoundReportDto } from './dto/create-found-report.dto';
import { UpdateFoundReportDto } from './dto/update-found-report.dto';

@Injectable()
export class FoundReportsService {
  constructor(private prisma: PrismaService) {}

  private code() {
    return (
      'F-' +
      Date.now().toString(36).toUpperCase() +
      '-' +
      Math.floor(1000 + Math.random() * 9000)
    );
  }

  create(dto: CreateFoundReportDto, userId?: string) {
    const { found_time, ...rest } = dto;
    return this.prisma.found_reports.create({
      data: {
        ...rest,
        case_code: this.code(),
        reporter_user_id: userId,
        found_time: found_time ? new Date(found_time) : undefined,
      } as any,
    });
  }

  findAll() {
    return this.prisma.found_reports.findMany({
      orderBy: { created_at: 'desc' },
    });
  }

  async findOne(id: string) {
    const item = await this.prisma.found_reports.findUnique({
      where: { id },
      include: { matches: true, lost_found_centres: true },
    });
    if (!item) throw new NotFoundException('Found report not found');
    return item;
  }

  update(id: string, dto: UpdateFoundReportDto) {
    const { found_time, ...rest } = dto as any;
    return this.prisma.found_reports.update({
      where: { id },
      data: {
        ...rest,
        ...(found_time ? { found_time: new Date(found_time) } : {}),
      },
    });
  }

  remove(id: string) {
    return this.prisma.found_reports.delete({ where: { id } });
  }
}
