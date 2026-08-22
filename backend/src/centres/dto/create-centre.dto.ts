import { IsNumber, IsOptional, IsString, IsNotEmpty } from 'class-validator';

export class CreateCentreDto {
  @IsString() @IsNotEmpty() name: string;
  @IsOptional() @IsNumber() latitude?: number;
  @IsOptional() @IsNumber() longitude?: number;
  @IsOptional() @IsString() zone?: string;
  @IsOptional() @IsString() landmark?: string;
  @IsOptional() @IsString() contact_phone?: string;
}
