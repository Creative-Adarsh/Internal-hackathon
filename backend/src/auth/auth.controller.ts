import { Body, Controller, Get, Post, UseGuards } from '@nestjs/common';
import { AuthService } from './auth.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { RequestOtpDto } from './dto/request-otp.dto';
import { VerifyOtpDto } from './dto/verify-otp.dto';
import { JwtAuthGuard } from './jwt-auth.guard';
import { CurrentUser } from './current-user.decorator';
import type { AuthUser } from './current-user.decorator';

@Controller('auth')
export class AuthController {
    constructor(private auth: AuthService) { }

    @Post('register')
    register(@Body() dto: RegisterDto) { return this.auth.register(dto); }

    @Post('login')
    login(@Body() dto: LoginDto) { return this.auth.login(dto); }

    @Post('request-otp')
    requestOtp(@Body() dto: RequestOtpDto) { return this.auth.requestOtp(dto); }

    @Post('verify-otp')
    verifyOtp(@Body() dto: VerifyOtpDto) { return this.auth.verifyOtp(dto); }

    @UseGuards(JwtAuthGuard)
    @Get('me')
    getMe(@CurrentUser() user: AuthUser) {
        return user;
    }
}