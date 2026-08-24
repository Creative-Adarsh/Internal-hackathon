import {
  IsIn,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
} from 'class-validator';

export class CreateFoundReportDto {
  @IsOptional() @IsString() person_name?: string;
  @IsOptional() @IsInt() approx_age?: number;
  @IsOptional() @IsIn(['male', 'female', 'other', 'unknown']) gender?: string;
  @IsOptional() @IsString() language?: string;
  @IsOptional() @IsString() clothing_description?: string;
  @IsOptional() @IsString() description?: string;
  @IsOptional() @IsString() photo_url?: string;
  @IsOptional() @IsNumber() found_latitude?: number;
  @IsOptional() @IsNumber() found_longitude?: number;
  @IsOptional() @IsString() found_location_name?: string;
  @IsOptional() @IsString() found_time?: string;
  @IsOptional() @IsString() remarks?: string;
  @IsOptional() @IsUUID() centre_id?: string;
  @IsIn([
    'found',
    'match_searching',
    'potential_match',
    'verified',
    'reunited',
    'closed',
  ])
  status?: string;
  @IsOptional() @IsUUID() matched_missing_report_id?: string;
  @IsOptional() @IsNumber() similarity_score?: number;
}
