import { IsString, IsOptional, IsNumber } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class PregnancyAdviceDto {
  @ApiProperty({
    description: 'Pregnancy-related question',
    example: 'What foods should I avoid during pregnancy?',
  })
  @IsString()
  question: string;

  @ApiProperty({
    description: 'Current pregnancy week',
    example: 12,
    required: false,
  })
  @IsOptional()
  @IsNumber()
  pregnancyWeek?: number;

  @ApiProperty({
    description: 'Current trimester',
    example: 'First',
    required: false,
  })
  @IsOptional()
  @IsString()
  trimester?: string;
}
