import { IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateProfileOnlyDto {
  @ApiProperty()
  @IsString()
  fullName: string;

  @ApiProperty()
  @IsString()
  userName: string;
}
