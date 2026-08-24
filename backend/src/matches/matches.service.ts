import { Injectable, NotFoundException, BadRequestException, Logger } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateMatchDto } from './dto/create-match.dto';
import { UpdateMatchDto } from './dto/update-match.dto';
import * as fs from 'fs';
import * as path from 'path';

@Injectable()
export class MatchesService {
  private readonly logger = new Logger(MatchesService.name);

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

  async searchByPhoto(file: Express.Multer.File) {
    if (!file) throw new BadRequestException('No image file provided for photo search.');

    const liveMissing = await this.prisma.missing_reports.findMany({
      where: {
        status: 'missing',
        photo_url: { not: null },
      },
      orderBy: { created_at: 'desc' },
      take: 50,
    });

    if (liveMissing.length === 0) {
      return {
        success: true,
        has_match: false,
        top_match: null,
        candidates: [],
        total_scanned: 0,
        message: 'No active missing reports with photos available in the system.',
      };
    }

    const faceServiceUrl =
      process.env.FACE_SIMILARITY_SERVICE_URL || 'http://127.0.0.1:8000';
    const candidates: any[] = [];

    for (const report of liveMissing) {
      if (!report.photo_url) continue;

      try {
        let candidateBuffer: Buffer | null = null;

        if (report.photo_url.startsWith('/uploads/') || report.photo_url.startsWith('uploads/')) {
          const filename = path.basename(report.photo_url);
          const diskPath = path.join(process.cwd(), 'uploads', filename);
          if (fs.existsSync(diskPath)) {
            candidateBuffer = fs.readFileSync(diskPath);
          }
        } else if (report.photo_url.startsWith('http://') || report.photo_url.startsWith('https://')) {
          const res = await fetch(report.photo_url);
          if (res.ok) {
            candidateBuffer = Buffer.from(await res.arrayBuffer());
          }
        }

        if (!candidateBuffer) continue;

        const formData = new FormData();
        formData.append(
          'image1',
          new Blob([new Uint8Array(file.buffer)]),
          file.originalname || 'query.jpg',
        );
        formData.append(
          'image2',
          new Blob([new Uint8Array(candidateBuffer)]),
          'candidate.jpg',
        );

        const compareResponse = await fetch(`${faceServiceUrl}/compare`, {
          method: 'POST',
          body: formData,
        });

        if (compareResponse.ok) {
          const data = (await compareResponse.json()) as any;
          const similarity = Number(data.similarity ?? 0);
          if (similarity >= 40) {
            candidates.push({
              missing_report_id: report.id,
              case_code: report.case_code,
              person_name: report.person_name,
              age: report.age,
              gender: report.gender,
              photo_url: report.photo_url,
              last_seen_location_name: report.last_seen_location_name,
              last_seen_time: report.last_seen_time,
              clothing_description: report.clothing_description,
              description: report.description,
              reporter_contact: report.reporter_contact,
              similarity_score: similarity,
              match: Boolean(data.match),
              message: 'Possible match — needs official verification',
            });
          }
        }
      } catch (err: any) {
        this.logger.warn(`Face comparison failed for report ${report.case_code}: ${err.message}`);
      }
    }

    candidates.sort((a, b) => b.similarity_score - a.similarity_score);

    const hasStrongMatch = candidates.length > 0 && candidates[0].similarity_score >= 50;

    return {
      success: true,
      has_match: hasStrongMatch,
      top_match: candidates[0] || null,
      candidates: candidates.slice(0, 5),
      total_scanned: liveMissing.length,
      message: hasStrongMatch
        ? 'Possible match found — needs official verification'
        : candidates.length > 0
          ? 'Low similarity candidate found — needs official verification'
          : 'No matching missing report found.',
    };
  }
}
