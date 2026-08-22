import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateNotificationDto } from './dto/create-notification.dto';

@Injectable()
export class NotificationsService {
  constructor(private prisma: PrismaService) {}

  create(dto: CreateNotificationDto) {
    return this.prisma.notifications.create({ data: dto as any });
  }

  findAllForUser(userId: string) {
    return this.prisma.notifications.findMany({
      where: { user_id: userId },
      orderBy: { created_at: 'desc' },
    });
  }

  async markRead(id: string) {
    const item = await this.prisma.notifications.findUnique({ where: { id } });
    if (!item) throw new NotFoundException('Notification not found');
    return this.prisma.notifications.update({
      where: { id },
      data: { is_read: true },
    });
  }

  remove(id: string) {
    return this.prisma.notifications.delete({ where: { id } });
  }
}
