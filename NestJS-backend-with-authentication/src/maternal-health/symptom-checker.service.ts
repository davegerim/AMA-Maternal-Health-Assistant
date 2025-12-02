import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AnalyzeSymptomsDto } from './dto/analyze-symptoms.dto';
import { PregnancyAdviceDto } from './dto/pregnancy-advice.dto';
import fetch from 'node-fetch';

// Type definitions for API responses
interface GrokChoice {
  message: {
    content: string;
  };
}

interface GrokResponse {
  choices: GrokChoice[];
}

@Injectable()
export class SymptomCheckerService {
  private readonly logger = new Logger(SymptomCheckerService.name);
  private readonly grokApiKey: string;
  private readonly grokBaseUrl = 'https://api.x.ai/v1';
  private readonly grokModel = 'grok-3-latest';

  constructor(private configService: ConfigService) {
    // Load API key from environment variables
    this.grokApiKey = this.configService.get<string>('XAI_API_KEY');
    
    if (!this.grokApiKey) {
      this.logger.warn('XAI_API_KEY not found in environment variables');
    }
  }

  async analyzeSymptoms(analyzeSymptomsDto: AnalyzeSymptomsDto) {
    try {
      const userMessage = this.buildUserMessage(analyzeSymptomsDto);

      const response = await fetch(`${this.grokBaseUrl}/chat/completions`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${this.grokApiKey}`,
        },
        body: JSON.stringify({
          messages: [
            {
              role: 'system',
              content: this.getSystemPrompt(),
            },
            {
              role: 'user',
              content: userMessage,
            },
          ],
          model: this.grokModel,
          stream: false,
          temperature: 0.3,
        }),
      });

      if (!response.ok) {
        throw new Error(
          `Grok AI API error: ${response.status} - ${response.statusText}`,
        );
      }

      const data = (await response.json()) as GrokResponse;
      const aiResponse = data.choices[0].message.content;

      return this.parseAIResponse(aiResponse);
    } catch (error) {
      this.logger.error('Error analyzing symptoms:', error);
      throw new Error(`Failed to analyze symptoms: ${error.message}`);
    }
  }

  async getPregnancyAdvice(pregnancyAdviceDto: PregnancyAdviceDto) {
    try {
      let userMessage = `Pregnancy question: ${pregnancyAdviceDto.question}`;

      if (pregnancyAdviceDto.pregnancyWeek) {
        userMessage += ` (Week ${pregnancyAdviceDto.pregnancyWeek}`;
        if (pregnancyAdviceDto.trimester) {
          userMessage += `, ${pregnancyAdviceDto.trimester} trimester`;
        }
        userMessage += ')';
      }

      const response = await fetch(`${this.grokBaseUrl}/chat/completions`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${this.grokApiKey}`,
        },
        body: JSON.stringify({
          messages: [
            {
              role: 'system',
              content: `You are a knowledgeable maternal health expert. Provide helpful, evidence-based advice about pregnancy-related questions. Be supportive, informative, and always recommend consulting healthcare providers for specific medical concerns. Keep responses concise but comprehensive.`,
            },
            {
              role: 'user',
              content: userMessage,
            },
          ],
          model: this.grokModel,
          stream: false,
          temperature: 0.4,
        }),
      });

      if (!response.ok) {
        throw new Error(
          `Grok AI API error: ${response.status} - ${response.statusText}`,
        );
      }

      const data = (await response.json()) as GrokResponse;
      return {
        answer: data.choices[0].message.content,
        source: 'Grok AI',
        timestamp: new Date().toISOString(),
      };
    } catch (error) {
      this.logger.error('Error getting pregnancy advice:', error);
      throw new Error(`Failed to get pregnancy advice: ${error.message}`);
    }
  }

  private getSystemPrompt(): string {
    return `You are an expert maternal health AI assistant specializing in pregnancy symptom analysis. Your role is to:

1. Analyze pregnancy-related symptoms and provide evidence-based insights
2. Assess risk levels (Low, Medium, High) based on symptom severity and combination
3. Provide specific, actionable recommendations
4. Always emphasize the importance of consulting healthcare providers
5. Be supportive and informative while maintaining medical accuracy

IMPORTANT GUIDELINES:
- Always prioritize safety and recommend medical consultation when appropriate
- Provide specific, actionable advice
- Consider pregnancy trimester and week when relevant
- Be culturally sensitive and supportive
- Never provide definitive medical diagnoses
- Always include a disclaimer about consulting healthcare providers

Respond in JSON format with the following structure:
{
  "riskLevel": "Low/Medium/High",
  "analysis": "Detailed analysis of symptoms",
  "recommendations": ["Recommendation 1", "Recommendation 2", "Recommendation 3"],
  "urgency": "Immediate/Within 24 hours/Within a week/Regular monitoring",
  "symptoms": ["Symptom 1", "Symptom 2"],
  "trimesterConsiderations": "Specific advice for the current trimester",
  "whenToSeekHelp": "Clear guidance on when to contact healthcare provider"
}`;
  }

  private buildUserMessage(dto: AnalyzeSymptomsDto): string {
    let message = 'I am experiencing the following symptoms: ';

    if (dto.symptoms) {
      message += dto.symptoms;
    }

    if (dto.selectedSymptoms && dto.selectedSymptoms.length > 0) {
      if (dto.symptoms) message += '. ';
      message += `Additionally, I have selected these symptoms: ${dto.selectedSymptoms.join(
        ', ',
      )}`;
    }

    if (dto.pregnancyWeek) {
      message += `. I am currently in week ${dto.pregnancyWeek} of pregnancy`;
    }

    if (dto.trimester) {
      message += ` (${dto.trimester} trimester)`;
    }

    message += '. Please analyze these symptoms and provide recommendations.';

    return message;
  }

  private parseAIResponse(aiResponse: string): any {
    try {
      // Try to parse as JSON first
      return JSON.parse(aiResponse);
    } catch (error) {
      // If JSON parsing fails, create a structured response from text
      return {
        riskLevel: 'Medium',
        analysis: aiResponse,
        recommendations: [
          'Monitor your symptoms closely',
          'Stay hydrated and get plenty of rest',
          'Contact your healthcare provider if symptoms worsen',
        ],
        urgency: 'Within a week',
        symptoms: [],
        trimesterConsiderations: 'Continue with regular prenatal care',
        whenToSeekHelp:
          'Contact your healthcare provider if you have concerns about your symptoms',
      };
    }
  }
}
