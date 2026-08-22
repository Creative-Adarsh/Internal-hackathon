import { Body, Controller, Post } from '@nestjs/common';
import { AuthService } from './auth.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { RequestOtpDto } from './dto/request-otp.dto';
import { VerifyOtpDto } from './dto/verify-otp.dto';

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
}