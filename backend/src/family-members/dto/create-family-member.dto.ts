import {
  IsInt,
  IsIn,
  IsNotEmpty,
  IsOptional,
  IsString,
  IsUUID,
} from 'class-validator';

export class CreateFamilyMemberDto {
  @IsOptional() @IsUUID() family_id?: string;
  @IsString() @IsNotEmpty() full_name: string;
  @IsOptional() @IsInt() age?: number;
  @IsOptional() @IsIn(['male', 'female', 'other', 'unknown']) gender?: string;
  @IsOptional() @IsString() photo_url?: string;
  @IsOptional() @IsString() phone?: string;
  @IsOptional() @IsString() relationship?: string;
}
