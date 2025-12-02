import { IsString, IsOptional, IsArray, IsNumber } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class AnalyzeSymptomsDto {
  @ApiProperty({
    description: 'User-described symptoms',
    example:
      'I have been experiencing nausea and fatigue for the past few days',
  })
  @IsString()
  symptoms: string;

  @ApiProperty({
    description: 'Selected symptoms from predefined list',
    example: ['Nausea', 'Fatigue', 'Headache'],
    type: [String],
  })
  @IsArray()
  @IsString({ each: true })
  selectedSymptoms: string[];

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
