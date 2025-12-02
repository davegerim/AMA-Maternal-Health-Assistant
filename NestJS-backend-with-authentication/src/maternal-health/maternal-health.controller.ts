import {
  Controller,
  Post,
  Get,
  Patch,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
  Request,
} from '@nestjs/common';
import { MaternalHealthService } from './maternal-health.service';
import { CreateMaternalProfileDto } from './dto/create-maternal-profile.dto';
import { CreateHealthAssessmentDto } from './dto/create-health-assessment.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { Public } from '../auth/jwt-public';
import { ApiTags, ApiOperation, ApiResponse } from '@nestjs/swagger';

@Controller('maternal-health')
@ApiTags('Maternal Health')
export class MaternalHealthController {
  constructor(private readonly maternalHealthService: MaternalHealthService) {}

  @Post('profile')
  @Public()
  @ApiOperation({ summary: 'Create maternal health profile' })
  @ApiResponse({ status: 201, description: 'Profile created successfully' })
  async createMaternalProfile(
    @Body() createMaternalProfileDto: CreateMaternalProfileDto,
  ) {
    // For initial profile creation, we'll get userId from the request body
    const { userId, ...profileData } = createMaternalProfileDto as any;
    return this.maternalHealthService.createMaternalProfile(
      userId,
      profileData,
    );
  }

  @Get('profile')
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get maternal health profile' })
  @ApiResponse({ status: 200, description: 'Profile retrieved successfully' })
  async getMaternalProfile(@Request() req) {
    return this.maternalHealthService.getMaternalProfile(req.user.id);
  }

  @Patch('profile')
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Update maternal health profile' })
  @ApiResponse({ status: 200, description: 'Profile updated successfully' })
  async updateMaternalProfile(
    @Request() req,
    @Body() updateData: Partial<CreateMaternalProfileDto>,
  ) {
    return this.maternalHealthService.updateMaternalProfile(
      req.user.id,
      updateData,
    );
  }

  @Post('health-assessment')
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Create health assessment' })
  @ApiResponse({ status: 201, description: 'Assessment created successfully' })
  async createHealthAssessment(
    @Request() req,
    @Body() createHealthAssessmentDto: CreateHealthAssessmentDto,
  ) {
    return this.maternalHealthService.createHealthAssessment(
      req.user.id,
      createHealthAssessmentDto,
    );
  }

  @Get('health-assessment')
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get health assessments' })
  @ApiResponse({
    status: 200,
    description: 'Assessments retrieved successfully',
  })
  async getHealthAssessments(
    @Request() req,
    @Query('limit') limit: number = 10,
  ) {
    return this.maternalHealthService.getHealthAssessments(req.user.id, limit);
  }

  @Get('health-assessment/:id')
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get health assessment by ID' })
  @ApiResponse({
    status: 200,
    description: 'Assessment retrieved successfully',
  })
  async getHealthAssessmentById(@Request() req, @Param('id') id: string) {
    return this.maternalHealthService.getHealthAssessmentById(req.user.id, id);
  }

  @Delete('health-assessment/:id')
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Delete health assessment' })
  @ApiResponse({ status: 200, description: 'Assessment deleted successfully' })
  async deleteHealthAssessment(@Request() req, @Param('id') id: string) {
    return this.maternalHealthService.deleteHealthAssessment(req.user.id, id);
  }

  @Get('pregnancy-progress')
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get pregnancy progress' })
  @ApiResponse({ status: 200, description: 'Progress retrieved successfully' })
  async getPregnancyProgress(@Request() req) {
    return this.maternalHealthService.getPregnancyProgress(req.user.id);
  }

  @Get('risk-assessment')
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get risk assessment' })
  @ApiResponse({
    status: 200,
    description: 'Risk assessment retrieved successfully',
  })
  async getRiskAssessment(@Request() req) {
    return this.maternalHealthService.getRiskAssessment(req.user.id);
  }
}
