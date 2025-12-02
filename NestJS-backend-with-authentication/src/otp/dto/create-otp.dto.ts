import { ApiProperty } from '@nestjs/swagger';
import { IsString, IsNumber } from 'class-validator';

export class CreateOtpDto {
  @ApiProperty()
  @IsNumber()
  otpcode: number;

  @ApiProperty()
  @IsString()
  userId: string;
}
