import { IsNotEmpty, IsOptional, IsString, IsUUID } from 'class-validator';

export class CreateNotificationDto {
  @IsUUID() user_id: string;
  @IsString() @IsNotEmpty() title: string;
  @IsOptional() @IsString() body?: string;
  @IsOptional() @IsString() type?: string;
  @IsOptional() @IsUUID() match_id?: string;
}
