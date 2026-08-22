import { IsIn, IsNotEmpty, IsOptional, IsString, Length } from 'class-validator';

export class VerifyOtpDto {
    @IsString() @IsNotEmpty() phone: string;
    @IsString() @Length(6, 6) code: string;
    @IsOptional() @IsString() full_name?: string;
    @IsOptional() @IsIn(['individual', 'family_head']) role?: string;
}