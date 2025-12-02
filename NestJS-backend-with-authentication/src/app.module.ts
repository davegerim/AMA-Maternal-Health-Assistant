import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { APP_GUARD } from '@nestjs/core';
import { JwtAuthGuard } from './auth/guards/jwt-auth.guard';
import { AuthModule } from './auth/auth.module';
import { RolesGuard } from './auth/guards/roles.guard';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { User } from './user/entities/user.entity';
import { Profile } from './profile/entities/profile.entity';
import { Otp } from './otp/entities/otp.entity';
import { MaternalProfile } from './maternal-health/entities/maternal-profile.entity';
import { HealthAssessment } from './maternal-health/entities/health-assessment.entity';
import { UserModule } from './user/user.module';
import { OtpModule } from './otp/otp.module';
import { MaternalHealthModule } from './maternal-health/maternal-health.module';
import { EmailModule } from './email/email.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      envFilePath: './src/config/development.env',
    }),
    TypeOrmModule.forRoot({
      type: 'sqlite',
      database: 'ama_maternal_health.db',
      entities: [User, Profile, Otp, MaternalProfile, HealthAssessment],
      synchronize: true,
      logging: true,
    }),
    AuthModule,
    UserModule,
    OtpModule,
    MaternalHealthModule,
    EmailModule,
  ],
  controllers: [AppController],
  providers: [
    AppService,
    {
      provide: APP_GUARD,
      useClass: JwtAuthGuard,
    },
    {
      provide: APP_GUARD,
      useClass: RolesGuard,
    },
  ],
})
export class AppModule {}
