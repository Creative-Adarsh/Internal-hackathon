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

  async create(dto: CreateFoundReportDto, userId?: string) {
    const { found_time, matched_missing_report_id, similarity_score, ...rest } = dto as any;

    // Determine nearest centre if coordinates provided and centre_id not set
    let assignedCentreId = rest.centre_id;
    if (!assignedCentreId && rest.found_latitude && rest.found_longitude) {
      const centres = await this.prisma.lost_found_centres.findMany();
      if (centres.length > 0) {
        let minDistance = Infinity;
        let nearestId: string | null = null;
        for (const c of centres) {
          if (c.latitude && c.longitude) {
            const d = this.calculateDistance(
              rest.found_latitude,
              rest.found_longitude,
              c.latitude,
              c.longitude,
            );
            if (d < minDistance) {
              minDistance = d;
              nearestId = c.id;
            }
          }
        }
        assignedCentreId = nearestId || undefined;
      }
    }

    const created = await this.prisma.found_reports.create({
      data: {
        ...rest,
        centre_id: assignedCentreId,
        case_code: this.code(),
        reporter_user_id: userId,
        found_time: found_time ? new Date(found_time) : undefined,
        status: matched_missing_report_id ? 'potential_match' : (rest.status || 'found'),
      } as any,
    });

    // If matched to an active missing report
    if (matched_missing_report_id) {
      try {
        const score = similarity_score ? Number(similarity_score) : 75.0;
        const match = await this.prisma.matches.create({
          data: {
            missing_report_id: matched_missing_report_id,
            found_report_id: created.id,
            confidence_score: score,
            photo_score: score,
            status: 'potential',
          },
        });

        const missingReport = await this.prisma.missing_reports.findUnique({
          where: { id: matched_missing_report_id },
        });

        if (missingReport && missingReport.reporter_user_id) {
          await this.prisma.notifications.create({
            data: {
              user_id: missingReport.reporter_user_id,
              match_id: match.id,
              title: 'Possible Match Alert',
              body: `A found person report (${created.case_code}) was linked to your report for ${missingReport.person_name}. Official verification will be coordinated.`,
              type: 'potential_match',
            },
          });
        }

        const departmentUsers = await this.prisma.users.findMany({
          where: { role: { in: ['lost_found', 'admin'] } },
        });

        if (departmentUsers.length > 0) {
          await this.prisma.notifications.createMany({
            data: departmentUsers.map((u) => ({
              user_id: u.id,
              match_id: match.id,
              title: 'New Found Person Linked',
              body: `An individual reported finding a match for missing person ${missingReport?.person_name || 'Unknown'} (${missingReport?.case_code || matched_missing_report_id}).`,
              type: 'potential_match',
            })),
          });
        }

        await this.prisma.case_status_history.create({
          data: {
            entity_type: 'found_report',
            entity_id: created.id,
            new_status: 'potential_match',
            changed_by: userId,
            note: `Auto-linked to missing report ${missingReport?.case_code || matched_missing_report_id} (Score: ${score}%)`,
          },
        });
      } catch (e) {
        // Continue if match linking had an error
      }
    }

    return created;
  }

  private calculateDistance(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371; // Radius of the Earth in km
    const dLat = (lat2 - lat1) * (Math.PI / 180);
    const dLon = (lon2 - lon1) * (Math.PI / 180);
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(lat1 * (Math.PI / 180)) *
        Math.cos(lat2 * (Math.PI / 180)) *
        Math.sin(dLon / 2) *
        Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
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
