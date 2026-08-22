import {
  Injectable,
  ConflictException,
  UnauthorizedException,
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
    const exists = await this.prisma.users.findFirst({ where: { email } });
    if (exists) throw new ConflictException('Email already registered');

    const password_hash = await bcrypt.hash(dto.password, 10);
    const role = dto.role ?? 'individual';
    const uniquePrefix = role === 'family_head' ? 'FAM' : role === 'lost_found' ? 'STF' : 'IND';
    const unique_code = `${uniquePrefix}-${Math.random().toString(36).substring(2, 8).toUpperCase()}`;

    const user = await this.prisma.users.create({
      data: {
        full_name: dto.full_name,
        email,
        phone: dto.phone,
        password_hash,
        role: role as any,
        is_approved: role === 'individual' || role === 'family_head',
        is_verified: false,
        unique_code,
      },
    });

    if (role === 'family_head') {
      const family_code = `FGRP-${Math.random().toString(36).substring(2, 8).toUpperCase()}`;
      await this.prisma.families.create({
        data: {
          family_name: `${dto.full_name}'s Family`,
          head_user_id: user.id,
          family_code,
        }
      });
    }

    await this.requestOtp({ email });
    return { requires_verification: true, email };
  }

  async login(dto: LoginDto) {
    const email = dto.email.toLowerCase().trim();
    const user = await this.prisma.users.findFirst({ where: { email } });
    if (!user || !user.password_hash)
      throw new UnauthorizedException('Invalid credentials');

    const ok = await bcrypt.compare(dto.password, user.password_hash);
    if (!ok) throw new UnauthorizedException('Invalid credentials');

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
    const expires_at = new Date(Date.now() + 5 * 60 * 1000);

    await this.prisma.otp_codes.create({
      data: { email, code_hash, expires_at },
    });

    await this.mail.sendOtp(email, code);

    // In dev (no SMTP configured) return the code so the flow is testable.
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
    if (!otp) throw new UnauthorizedException('Request an OTP first');
    if (otp.expires_at < new Date())
      throw new UnauthorizedException('OTP expired');
    if (otp.attempts >= 5)
      throw new UnauthorizedException('Too many attempts');

    const ok = await bcrypt.compare(dto.code, otp.code_hash);
    if (!ok) {
      await this.prisma.otp_codes.update({
        where: { id: otp.id },
        data: { attempts: { increment: 1 } },
      });
      throw new UnauthorizedException('Invalid OTP');
    }

    await this.prisma.otp_codes.deleteMany({ where: { email } });

    let user = await this.prisma.users.findFirst({ where: { email } });
    if (!user) {
      const role = dto.role ?? 'individual';
      const uniquePrefix = role === 'family_head' ? 'FAM' : role === 'lost_found' ? 'STF' : 'IND';
      const unique_code = `${uniquePrefix}-${Math.random().toString(36).substring(2, 8).toUpperCase()}`;

      user = await this.prisma.users.create({
        data: {
          full_name: dto.full_name ?? 'New User',
          email,
          phone: dto.phone,
          role: role as any,
          is_approved: true,
          is_verified: true,
          unique_code,
        },
      });

      if (role === 'family_head') {
        const family_code = `FGRP-${Math.random().toString(36).substring(2, 8).toUpperCase()}`;
        await this.prisma.families.create({
          data: {
            family_name: `${user.full_name}'s Family`,
            head_user_id: user.id,
            family_code,
          }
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

  private sign(user: any) {
    const payload = {
      sub: user.id,
      role: user.role,
      email: user.email,
      phone: user.phone,
      unique_code: user.unique_code,
    };
    return {
      access_token: this.jwt.sign(payload),
      user: {
        id: user.id,
        full_name: user.full_name,
        role: user.role,
        email: user.email,
        phone: user.phone,
        unique_code: user.unique_code,
      },
    };
  }
}
