import {
  IsBoolean,
  IsEmail,
  IsIn,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
} from 'class-validator';

export class CreateUserDto {
  @IsString() @IsNotEmpty() full_name: string;
  @IsOptional() @IsEmail() email?: string;
  @IsOptional() @IsString() phone?: string;
  @IsOptional() @IsString() photo_url?: string;
  @IsOptional()
  @IsIn(['individual', 'family_head', 'lost_found', 'admin'])
  role?: string;
  @IsOptional() @IsBoolean() is_approved?: boolean;
  @IsOptional() @IsInt() age?: number;
  @IsOptional() @IsString() gender?: string;
  @IsOptional() @IsString() city_state?: string;
  @IsOptional() @IsString() emergency_contact?: string;
}
