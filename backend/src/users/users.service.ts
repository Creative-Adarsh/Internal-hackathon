import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateUserDto } from './dto/create-user.dto';
import { UpdateUserDto } from './dto/update-user.dto';

const publicUser = {
  id: true,
  full_name: true,
  email: true,
  phone: true,
  role: true,
  photo_url: true,
  is_active: true,
  is_approved: true,
  created_at: true,
};

@Injectable()
export class UsersService {
  constructor(private prisma: PrismaService) {}

  create(dto: CreateUserDto) {
    return this.prisma.users.create({
      data: dto as any,
      select: publicUser,
    });
  }

  findAll() {
    return this.prisma.users.findMany({
      orderBy: { created_at: 'desc' },
      select: publicUser,
    });
  }

  async findOne(id: string) {
    const user = await this.prisma.users.findUnique({
      where: { id },
      select: publicUser,
    });
    if (!user) throw new NotFoundException('User not found');
    return user;
  }

  update(id: string, dto: UpdateUserDto) {
    return this.prisma.users.update({
      where: { id },
      data: dto as any,
      select: publicUser,
    });
  }

  remove(id: string) {
    return this.prisma.users.delete({ where: { id }, select: publicUser });
  }
}
