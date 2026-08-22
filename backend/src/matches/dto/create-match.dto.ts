import { IsIn, IsNumber, IsOptional, IsUUID } from 'class-validator';

export class CreateMatchDto {
  @IsUUID() missing_report_id: string;
  @IsUUID() found_report_id: string;
  @IsOptional() @IsNumber() confidence_score?: number;
  @IsOptional() @IsNumber() photo_score?: number;
  @IsOptional() @IsNumber() profile_score?: number;
  @IsOptional() @IsNumber() location_score?: number;
  @IsOptional() @IsNumber() time_score?: number;
  @IsOptional()
  @IsIn(['potential', 'under_verification', 'verified', 'rejected', 'reunited'])
  status?: string;
}
