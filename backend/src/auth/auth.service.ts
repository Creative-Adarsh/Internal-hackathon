import { Injectable, ConflictException, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcrypt';
import { PrismaService } from '../prisma/prisma.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';

@Injectable()
export class AuthService {
    constructor(private prisma: PrismaService, private jwt: JwtService) { }

    async register(dto: RegisterDto) {
        const exists = await this.prisma.users.findFirst({ where: { phone: dto.phone } });
        if (exists) throw new ConflictException('Phone already registered');

        const password_hash = await bcrypt.hash(dto.password, 10);
        const role = dto.role ?? 'individual';

        const user = await this.prisma.users.create({
            data: {
                full_name: dto.full_name,
                phone: dto.phone,
                email: dto.email,
                password_hash,
                role: role as any,
                is_approved: role === 'individual' || role === 'family_head',
            },
        });
        return this.sign(user);
    }

    async login(dto: LoginDto) {
        const user = await this.prisma.users.findFirst({ where: { phone: dto.phone } });
        if (!user || !user.password_hash) throw new UnauthorizedException('Invalid credentials');

        const ok = await bcrypt.compare(dto.password, user.password_hash);
        if (!ok) throw new UnauthorizedException('Invalid credentials');
        return this.sign(user);
    }

    private sign(user: any) {
        const payload = { sub: user.id, role: user.role, phone: user.phone };
        return {
            access_token: this.jwt.sign(payload),
            user: { id: user.id, full_name: user.full_name, role: user.role, phone: user.phone },
        };
    }
}