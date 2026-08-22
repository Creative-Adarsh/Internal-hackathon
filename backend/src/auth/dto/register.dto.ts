import { IsEmail, IsIn, IsNotEmpty, IsOptional, IsString, MinLength } from 'class-validator';

export class RegisterDto {
    @IsString() @IsNotEmpty() full_name: string;
    @IsString() @IsNotEmpty() phone: string;
    @IsOptional() @IsEmail() email?: string;
    @IsString() @MinLength(6) password: string;
    @IsOptional() @IsIn(['individual', 'family_head', 'lost_found', 'admin']) role?: string;
}