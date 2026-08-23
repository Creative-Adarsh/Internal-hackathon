import {
  IsIn,
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
} from 'class-validator';

export class CreateMissingReportDto {
  @IsString() @IsNotEmpty() person_name: string;
  @IsOptional() @IsInt() age?: number;
  @IsOptional() @IsIn(['male', 'female', 'other', 'unknown']) gender?: string;
  @IsOptional() @IsString() photo_url?: string;
  @IsOptional() @IsString() clothing_description?: string;
  @IsOptional() @IsString() description?: string;
  @IsOptional() @IsNumber() last_seen_latitude?: number;
  @IsOptional() @IsNumber() last_seen_longitude?: number;
  @IsOptional() @IsString() last_seen_location_name?: string;
  @IsOptional() @IsString() last_seen_time?: string;
  @IsOptional() @IsString() reporter_contact?: string;
  @IsOptional() @IsUUID() family_member_id?: string;
  @IsOptional()
  @IsIn([
    'missing',
    'potential_match',
    'under_verification',
    'found',
    'reunited',
    'closed',
  ])
  status?: string;
}
