import { IsNotEmpty, IsString, Matches } from 'class-validator';

export class RequestOtpDto {
    @IsString()
    @IsNotEmpty()
    @Matches(/^[0-9]{10}$/, { message: 'phone must be 10 digits' })
    phone: string;
}