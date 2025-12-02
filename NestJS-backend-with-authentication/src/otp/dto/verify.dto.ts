import { ApiProperty } from '@nestjs/swagger';
import { IsString, IsNumber } from 'class-validator';

export class VerifyOtpDto {
  @ApiProperty()
  @IsNumber()
  otpcode: number;

  @ApiProperty()
  @IsString()
  userId: string;
}
