import { IsNotEmpty, IsString } from 'class-validator';

export class CreateFamilyDto {
  @IsString() @IsNotEmpty() family_name: string;
}
