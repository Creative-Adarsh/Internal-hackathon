import {
  Injectable,
  ConflictException,
  UnauthorizedException,
  BadRequestException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcrypt';
import { PrismaService } from '../prisma/prisma.service';
import { MailService } from './mail.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { RequestOtpDto } from './dto/request-otp.dto';
import { VerifyOtpDto } from './dto/verify-otp.dto';

@Injectable()
export class AuthService {
  constructor(
    private prisma: PrismaService,
    private jwt: JwtService,
    private mail: MailService,
  ) {}

  async register(dto: RegisterDto) {
    const email = dto.email.toLowerCase().trim();
    const existing = await this.prisma.users.findFirst({ where: { email } });
    const role = (dto.role ?? 'individual') as any;
    const password_hash = await bcrypt.hash(dto.password, 10);

    if (existing) {
      // If user already exists: make registration idempotent
      // Check if credentials match or if account was recently created unverified/pending
      let isSamePassword = false;
      if (existing.password_hash) {
        isSamePassword = await bcrypt.compare(dto.password, existing.password_hash);
      }

      if (isSamePassword || !existing.is_verified) {
        // Update user information and return session
        const updated = await this.prisma.users.update({
          where: { id: existing.id },
          data: {
            full_name: dto.full_name || existing.full_name,
            phone: dto.phone || existing.phone,
            password_hash,
            role,
            is_verified: true,
            is_approved: role === 'individual' || role === 'family_head',
          },
        });

        if (role === 'family_head') {
          const existingFamily = await this.prisma.families.findFirst({
            where: { head_user_id: updated.id },
          });
          if (!existingFamily) {
            const baseCode = Math.random().toString(36).substring(2, 6).toUpperCase();
            await this.prisma.families.create({
              data: {
                family_name: `${updated.full_name}'s Family`,
                head_user_id: updated.id,
                family_code: baseCode,
              },
            });
          }
        }

        return this.sign(updated);
      }

      throw new ConflictException({
        code: 'EMAIL_ALREADY_REGISTERED',
        message: 'This email is already registered. Please log in instead.',
      });
    }

    const baseCode = Math.random().toString(36).substring(2, 6).toUpperCase();
    const unique_code =
      role === 'family_head'
        ? `${baseCode}-01`
        : role === 'lost_found'
          ? `${baseCode}-99`
          : `${baseCode}-00`;

    const user = await this.prisma.users.create({
      data: {
        full_name: dto.full_name,
        email,
        phone: dto.phone,
        password_hash,
        role,
        is_approved: role === 'individual' || role === 'family_head',
        is_verified: true,
        unique_code,
      },
    });

    if (role === 'family_head') {
      await this.prisma.families.create({
        data: {
          family_name: `${dto.full_name}'s Family`,
          head_user_id: user.id,
          family_code: baseCode,
        },
      });
    }

    return this.sign(user);
  }

  async login(dto: LoginDto) {
    const email = dto.email.toLowerCase().trim();
    const user = await this.prisma.users.findFirst({ where: { email } });
    if (!user || !user.password_hash) {
      throw new UnauthorizedException({
        code: 'INVALID_CREDENTIALS',
        message: 'Invalid email or password',
      });
    }

    const ok = await bcrypt.compare(dto.password, user.password_hash);
    if (!ok) {
      throw new UnauthorizedException({
        code: 'INVALID_CREDENTIALS',
        message: 'Invalid email or password',
      });
    }

    if (!user.is_verified) {
      await this.requestOtp({ email });
      return { requires_verification: true, email };
    }

    return this.sign(user);
  }

  async requestOtp(dto: RequestOtpDto) {
    const email = dto.email.toLowerCase().trim();
    const code = String(Math.floor(100000 + Math.random() * 900000));
    const code_hash = await bcrypt.hash(code, 10);
    const expires_at = new Date(Date.now() + 10 * 60 * 1000); // 10 minutes

    await this.prisma.otp_codes.create({
      data: { email, code_hash, expires_at },
    });

    try {
      await this.mail.sendOtp(email, code);
    } catch (e) {
      // In dev or offline, logging OTP is acceptable
    }

    const devMode = !this.mail.enabled;
    return {
      message: devMode ? 'OTP generated (dev mode)' : 'OTP sent to email',
      ...(devMode ? { dev_otp: code } : {}),
    };
  }

  async verifyOtp(dto: VerifyOtpDto) {
    const email = dto.email.toLowerCase().trim();
    const otp = await this.prisma.otp_codes.findFirst({
      where: { email },
      orderBy: { created_at: 'desc' },
    });
    if (!otp) {
      throw new UnauthorizedException({
        code: 'OTP_NOT_REQUESTED',
        message: 'Please request an OTP first',
      });
    }
    if (otp.expires_at < new Date()) {
      throw new UnauthorizedException({
        code: 'OTP_EXPIRED',
        message: 'OTP has expired. Please request a new one.',
      });
    }
    if (otp.attempts >= 5) {
      throw new UnauthorizedException({
        code: 'TOO_MANY_ATTEMPTS',
        message: 'Too many incorrect attempts. Please request a new OTP.',
      });
    }

    const ok = await bcrypt.compare(dto.code, otp.code_hash);
    if (!ok) {
      await this.prisma.otp_codes.update({
        where: { id: otp.id },
        data: { attempts: { increment: 1 } },
      });
      throw new UnauthorizedException({
        code: 'INVALID_OTP',
        message: 'Incorrect verification code. Please check and try again.',
      });
    }

    await this.prisma.otp_codes.deleteMany({ where: { email } });

    if (dto.verify_only) {
      return { verified: true, email };
    }

    let user = await this.prisma.users.findFirst({ where: { email } });
    if (!user) {
      const role = (dto.role ?? 'individual') as any;
      const baseCode = Math.random().toString(36).substring(2, 6).toUpperCase();
      const unique_code =
        role === 'family_head'
          ? `${baseCode}-01`
          : role === 'lost_found'
            ? `${baseCode}-99`
            : `${baseCode}-00`;

      user = await this.prisma.users.create({
        data: {
          full_name: dto.full_name ?? 'New User',
          email,
          phone: dto.phone,
          role,
          is_approved: true,
          is_verified: true,
          unique_code,
        },
      });

      if (role === 'family_head') {
        await this.prisma.families.create({
          data: {
            family_name: `${user.full_name}'s Family`,
            head_user_id: user.id,
            family_code: baseCode,
          },
        });
      }
    } else {
      user = await this.prisma.users.update({
        where: { id: user.id },
        data: { is_verified: true },
      });
    }
    return this.sign(user);
  }

  private async sign(user: any) {
    const payload = {
      sub: user.id,
      role: user.role,
      email: user.email,
      phone: user.phone,
      unique_code: user.unique_code,
    };

    // Check if user belongs to a family (as head or member)
    let familyInfo: any = null;
    const headFamily = await this.prisma.families.findFirst({
      where: { head_user_id: user.id },
      select: { family_code: true, family_name: true, id: true },
    });
    if (headFamily) {
      familyInfo = headFamily;
    } else {
      const memberLink = await this.prisma.family_members.findFirst({
        where: { user_id: user.id },
        include: { families: { select: { family_code: true, family_name: true, id: true } } },
      });
      if (memberLink?.families) {
        familyInfo = memberLink.families;
      }
    }

    return {
      access_token: this.jwt.sign(payload),
      user: {
        id: user.id,
        full_name: user.full_name,
        role: user.role,
        email: user.email,
        phone: user.phone,
        unique_code: user.unique_code,
        photo_url: user.photo_url,
        family_code: familyInfo?.family_code,
        family_name: familyInfo?.family_name,
        family_id: familyInfo?.id,
      },
    };
  }
}
