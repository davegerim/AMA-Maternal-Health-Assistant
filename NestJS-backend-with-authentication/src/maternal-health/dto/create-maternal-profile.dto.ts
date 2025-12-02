import {
  IsString,
  IsNumber,
  IsArray,
  IsOptional,
  IsDateString,
  IsIn,
} from 'class-validator';

export class CreateMaternalProfileDto {
  @IsString()
  @IsIn(['pregnant_woman', 'chw'])
  userType: string;

  @IsNumber()
  age: number;

  @IsNumber()
  weight: number;

  @IsNumber()
  systolicBP: number;

  @IsNumber()
  diastolicBP: number;

  @IsOptional()
  @IsString()
  healthIssues?: string;

  @IsString()
  emergencyContact: string;

  @IsString()
  location: string;

  @IsOptional()
  @IsDateString()
  lastPeriodDate?: string;

  @IsOptional()
  @IsDateString()
  conceptionDate?: string;

  @IsDateString()
  dueDate: string;

  @IsNumber()
  currentWeek: number;
}
