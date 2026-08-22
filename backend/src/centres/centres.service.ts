import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateCentreDto } from './dto/create-centre.dto';
import { UpdateCentreDto } from './dto/update-centre.dto';

@Injectable()
export class CentresService {
  constructor(private prisma: PrismaService) {}

  create(dto: CreateCentreDto) {
    return this.prisma.lost_found_centres.create({ data: dto as any });
  }

  findAll() {
    return this.prisma.lost_found_centres.findMany({
      orderBy: { name: 'asc' },
    });
  }

  async findOne(id: string) {
    const item = await this.prisma.lost_found_centres.findUnique({
      where: { id },
    });
    if (!item) throw new NotFoundException('Centre not found');
    return item;
  }

  update(id: string, dto: UpdateCentreDto) {
    return this.prisma.lost_found_centres.update({
      where: { id },
      data: dto as any,
    });
  }

  remove(id: string) {
    return this.prisma.lost_found_centres.delete({ where: { id } });
  }
}
