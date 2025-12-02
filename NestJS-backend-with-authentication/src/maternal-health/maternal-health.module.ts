import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { MaternalHealthService } from './maternal-health.service';
import { MaternalHealthController } from './maternal-health.controller';
import { MaternalProfile } from './entities/maternal-profile.entity';
import { HealthAssessment } from './entities/health-assessment.entity';
import { User } from '../user/entities/user.entity';

@Module({
  imports: [
    TypeOrmModule.forFeature([MaternalProfile, HealthAssessment, User]),
  ],
  controllers: [MaternalHealthController],
  providers: [MaternalHealthService],
  exports: [MaternalHealthService],
})
export class MaternalHealthModule {}
