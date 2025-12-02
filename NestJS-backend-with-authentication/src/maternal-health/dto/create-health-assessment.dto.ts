import { IsString, IsArray, IsIn, IsOptional } from 'class-validator';

export class CreateHealthAssessmentDto {
  @IsOptional()
  @IsString()
  symptoms?: string;

  @IsString()
  @IsIn(['Low', 'Medium', 'High'])
  riskLevel: string;

  @IsOptional()
  @IsString()
  recommendations?: string;
}
