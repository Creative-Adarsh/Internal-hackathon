import {
  IsEmail,
  IsIn,
  IsOptional,
  IsString,
  Length,
} from 'class-validator';

export class VerifyOtpDto {
  @IsEmail() email: string;
  @IsString() @Length(6, 6) code: string;
  @IsOptional() @IsString() full_name?: string;
  @IsOptional() @IsString() phone?: string;
  @IsOptional() @IsIn(['individual', 'family_head']) role?: string;
  @IsOptional() verify_only?: boolean;
}
