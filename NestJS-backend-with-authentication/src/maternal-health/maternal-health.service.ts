import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { MaternalProfile } from './entities/maternal-profile.entity';
import { HealthAssessment } from './entities/health-assessment.entity';
import { CreateMaternalProfileDto } from './dto/create-maternal-profile.dto';
import { CreateHealthAssessmentDto } from './dto/create-health-assessment.dto';
import { User } from 'src/user/entities/user.entity';

@Injectable()
export class MaternalHealthService {
  constructor(
    @InjectRepository(MaternalProfile)
    private maternalProfileRepository: Repository<MaternalProfile>,
    @InjectRepository(HealthAssessment)
    private healthAssessmentRepository: Repository<HealthAssessment>,
    @InjectRepository(User)
    private userRepository: Repository<User>,
  ) {}

  async createMaternalProfile(
    userId: string,
    createMaternalProfileDto: CreateMaternalProfileDto,
  ) {
    const user = await this.userRepository.findOne({ where: { id: userId } });
    if (!user) {
      throw new NotFoundException('User not found');
    }

    const maternalProfile = this.maternalProfileRepository.create({
      ...createMaternalProfileDto,
      healthIssues: Array.isArray(createMaternalProfileDto.healthIssues)
        ? createMaternalProfileDto.healthIssues.join(',')
        : createMaternalProfileDto.healthIssues,
      user,
      lastPeriodDate: createMaternalProfileDto.lastPeriodDate
        ? new Date(createMaternalProfileDto.lastPeriodDate)
        : null,
      conceptionDate: createMaternalProfileDto.conceptionDate
        ? new Date(createMaternalProfileDto.conceptionDate)
        : null,
      dueDate: new Date(createMaternalProfileDto.dueDate),
    });

    return await this.maternalProfileRepository.save(maternalProfile);
  }

  async getMaternalProfile(userId: string) {
    const profile = await this.maternalProfileRepository.findOne({
      where: { user: { id: userId } },
      relations: ['user'],
    });

    if (!profile) {
      throw new NotFoundException('Maternal profile not found');
    }

    return profile;
  }

  async updateMaternalProfile(
    userId: string,
    updateData: Partial<CreateMaternalProfileDto>,
  ) {
    const profile = await this.getMaternalProfile(userId);

    Object.assign(profile, updateData);
    profile.updatedAt = new Date();

    if (updateData.lastPeriodDate) {
      profile.lastPeriodDate = new Date(updateData.lastPeriodDate);
    }
    if (updateData.conceptionDate) {
      profile.conceptionDate = new Date(updateData.conceptionDate);
    }
    if (updateData.dueDate) {
      profile.dueDate = new Date(updateData.dueDate);
    }

    return await this.maternalProfileRepository.save(profile);
  }

  async createHealthAssessment(
    userId: string,
    createHealthAssessmentDto: CreateHealthAssessmentDto,
  ) {
    const user = await this.userRepository.findOne({ where: { id: userId } });
    if (!user) {
      throw new NotFoundException('User not found');
    }

    const healthAssessment = this.healthAssessmentRepository.create({
      ...createHealthAssessmentDto,
      symptoms: Array.isArray(createHealthAssessmentDto.symptoms)
        ? createHealthAssessmentDto.symptoms.join(',')
        : createHealthAssessmentDto.symptoms,
      recommendations: Array.isArray(createHealthAssessmentDto.recommendations)
        ? createHealthAssessmentDto.recommendations.join(',')
        : createHealthAssessmentDto.recommendations,
      user,
      assessmentDate: new Date(),
    });

    return await this.healthAssessmentRepository.save(healthAssessment);
  }

  async getHealthAssessments(userId: string, limit: number = 10) {
    return await this.healthAssessmentRepository.find({
      where: { user: { id: userId } },
      order: { assessmentDate: 'DESC' },
      take: limit,
      relations: ['user'],
    });
  }

  async getHealthAssessmentById(userId: string, assessmentId: string) {
    const assessment = await this.healthAssessmentRepository.findOne({
      where: { id: assessmentId, user: { id: userId } },
      relations: ['user'],
    });

    if (!assessment) {
      throw new NotFoundException('Health assessment not found');
    }

    return assessment;
  }

  async deleteHealthAssessment(userId: string, assessmentId: string) {
    const assessment = await this.getHealthAssessmentById(userId, assessmentId);
    await this.healthAssessmentRepository.remove(assessment);
    return { message: 'Health assessment deleted successfully' };
  }

  async getPregnancyProgress(userId: string) {
    const profile = await this.getMaternalProfile(userId);

    const now = new Date();
    const pregnancyStart = new Date(profile.dueDate);
    pregnancyStart.setDate(pregnancyStart.getDate() - 280); // 40 weeks = 280 days

    const daysSinceStart = Math.floor(
      (now.getTime() - pregnancyStart.getTime()) / (1000 * 60 * 60 * 24),
    );
    const currentWeek = Math.max(
      0,
      Math.min(40, Math.floor(daysSinceStart / 7)),
    );
    const daysUntilDue = Math.max(
      0,
      Math.floor(
        (new Date(profile.dueDate).getTime() - now.getTime()) /
          (1000 * 60 * 60 * 24),
      ),
    );

    return {
      currentWeek,
      daysUntilDue,
      progressPercentage: (currentWeek / 40) * 100,
      trimester:
        currentWeek <= 12 ? 'First' : currentWeek <= 27 ? 'Second' : 'Third',
    };
  }

  async getRiskAssessment(userId: string) {
    const profile = await this.getMaternalProfile(userId);

    const hasHighBP = profile.systolicBP > 140 || profile.diastolicBP > 90;
    const healthIssuesArray = profile.healthIssues
      ? profile.healthIssues.split(',')
      : [];
    const hasHighRiskConditions = healthIssuesArray.some((issue) =>
      [
        'Diabetes',
        'High Blood Pressure',
        'Heart Disease',
        'Previous Pregnancy Complications',
      ].includes(issue.trim()),
    );

    let riskLevel = 'Low';
    if (hasHighRiskConditions || hasHighBP) {
      riskLevel = 'High';
    } else if (healthIssuesArray.length > 0) {
      riskLevel = 'Medium';
    }

    return {
      riskLevel,
      hasHighBP,
      hasHighRiskConditions,
      healthIssues: healthIssuesArray,
      recommendations: this.generateRecommendations(riskLevel, profile),
    };
  }

  private generateRecommendations(
    riskLevel: string,
    profile: MaternalProfile,
  ): string[] {
    const recommendations = [];

    if (riskLevel === 'High') {
      recommendations.push(
        'Schedule immediate consultation with your healthcare provider',
      );
      recommendations.push('Monitor your blood pressure daily');
      recommendations.push('Follow up with your doctor weekly');
    } else if (riskLevel === 'Medium') {
      recommendations.push(
        'Schedule regular check-ups with your healthcare provider',
      );
      recommendations.push('Monitor your symptoms closely');
      recommendations.push('Maintain a healthy lifestyle');
    } else {
      recommendations.push('Continue with regular prenatal care');
      recommendations.push('Maintain a balanced diet and exercise routine');
      recommendations.push('Attend all scheduled appointments');
    }

    if (profile.weight > 0) {
      recommendations.push(
        "Monitor your weight gain according to your doctor's recommendations",
      );
    }

    return recommendations;
  }
}
