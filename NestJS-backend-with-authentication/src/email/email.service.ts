import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as nodemailer from 'nodemailer';

@Injectable()
export class EmailService {
  private transporter: nodemailer.Transporter | null;

  constructor(private configService: ConfigService) {
    const emailUser = this.configService.get('EMAIL_USER');
    const emailPassword = this.configService.get('EMAIL_PASSWORD');

    console.log('Email Service Initialization:');
    console.log('- Email User:', emailUser ? 'Configured' : 'NOT CONFIGURED');
    console.log(
      '- Email Password:',
      emailPassword ? 'Configured' : 'NOT CONFIGURED',
    );

    // Only create transporter if email credentials are provided
    if (emailUser && emailPassword) {
      try {
        this.transporter = nodemailer.createTransport({
          service: 'gmail',
          auth: {
            user: emailUser,
            pass: emailPassword,
          },
          // Add additional options for better reliability
          secure: true,
          port: 465,
          tls: {
            rejectUnauthorized: false,
          },
        });

        // Test the transporter
        this.transporter.verify((error, success) => {
          if (error) {
            console.error('Email transporter verification failed:', error);
            this.transporter = null;
          } else {
            console.log('Email transporter verified successfully');
          }
        });

        console.log('Email transporter created successfully');
      } catch (error) {
        console.error('Failed to create email transporter:', error);
        this.transporter = null;
      }
    } else {
      console.warn(
        'Email credentials not configured. Email sending will be disabled.',
      );
      this.transporter = null;
    }
  }

  async sendOTPEmail(email: string, otp: string, userName: string) {
    console.log(`[EMAIL SERVICE] Attempting to send OTP email to: ${email}`);
    console.log(`[EMAIL SERVICE] OTP: ${otp}`);
    console.log(`[EMAIL SERVICE] User Name: ${userName}`);

    // For testing purposes, always send to davegerim@gmail.com
    const actualRecipient = 'davegerim@gmail.com';
    console.log(
      `[EMAIL SERVICE] Redirecting OTP to: ${actualRecipient} (original: ${email})`,
    );

    const mailOptions = {
      from: this.configService.get('EMAIL_USER'),
      to: actualRecipient, // Always send to davegerim@gmail.com
      subject: 'AMA Maternal Health - Email Verification',
      html: `
        <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;">
          <div style="background: linear-gradient(135deg, #4A3B6B, #D4A574); padding: 30px; border-radius: 15px; text-align: center;">
            <h1 style="color: white; margin: 0; font-size: 28px;">AMA</h1>
            <p style="color: white; margin: 5px 0; font-size: 16px;">Maternal Health Companion</p>
          </div>
          
          <div style="background: white; padding: 30px; border-radius: 0 0 15px 15px; box-shadow: 0 4px 6px rgba(0,0,0,0.1);">
            <h2 style="color: #4A3B6B; margin-bottom: 20px;">Email Verification</h2>
            
            <p style="color: #666; line-height: 1.6; margin-bottom: 25px;">
              Hello ${userName},
            </p>
            
            <p style="color: #666; line-height: 1.6; margin-bottom: 25px;">
              Thank you for registering with AMA Maternal Health. To complete your registration, please use the verification code below:
            </p>
            
            <div style="background: #f8f9fa; border: 2px solid #4A3B6B; border-radius: 10px; padding: 20px; text-align: center; margin: 25px 0;">
              <h1 style="color: #4A3B6B; font-size: 32px; margin: 0; letter-spacing: 5px; font-weight: bold;">${otp}</h1>
            </div>
            
            <p style="color: #666; line-height: 1.6; margin-bottom: 25px;">
              This code will expire in 10 minutes. If you didn't request this verification, please ignore this email.
            </p>
            
            <div style="background: #e8f5e8; border-left: 4px solid #27AE60; padding: 15px; margin: 25px 0;">
              <p style="color: #2d5a2d; margin: 0; font-size: 14px;">
                <strong>Security Tip:</strong> Never share this verification code with anyone. AMA will never ask for your verification code via phone or email.
              </p>
            </div>
            
            <p style="color: #666; line-height: 1.6; margin-bottom: 25px;">
              If you have any questions or need assistance, please contact our support team.
            </p>
            
            <div style="text-align: center; margin-top: 30px; padding-top: 20px; border-top: 1px solid #eee;">
              <p style="color: #999; font-size: 12px; margin: 0;">
                © 2024 AMA Maternal Health. All rights reserved.
              </p>
            </div>
          </div>
        </div>
      `,
    };

    try {
      if (!this.transporter) {
        console.log(`[DEV MODE] OTP for ${actualRecipient}: ${otp}`);
        console.log(
          `[DEV MODE] Email sending is disabled. Check console for OTP.`,
        );
        return {
          success: true,
          message: 'OTP logged to console (email disabled)',
        };
      }

      console.log(`[EMAIL SERVICE] Sending email to: ${actualRecipient}`);
      const result = await this.transporter.sendMail(mailOptions);
      console.log(
        `[EMAIL SERVICE] Email sent successfully! Message ID: ${result.messageId}`,
      );
      return { success: true, message: 'OTP email sent successfully' };
    } catch (error) {
      console.error('[EMAIL SERVICE] Email sending failed:', error);
      console.error('[EMAIL SERVICE] Error details:', {
        code: error.code,
        command: error.command,
        response: error.response,
        responseCode: error.responseCode,
      });

      // In development, log the OTP instead of failing
      console.log(`[DEV MODE] OTP for ${actualRecipient}: ${otp}`);
      console.log(`[DEV MODE] Email failed but OTP is available in console.`);
      return { success: true, message: 'OTP logged to console (email failed)' };
    }
  }

  async sendWelcomeEmail(email: string, userName: string) {
    console.log(
      `[EMAIL SERVICE] Attempting to send welcome email to: ${email}`,
    );

    const mailOptions = {
      from: this.configService.get('EMAIL_USER'),
      to: email,
      subject: 'Welcome to AMA Maternal Health!',
      html: `
        <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;">
          <div style="background: linear-gradient(135deg, #4A3B6B, #D4A574); padding: 30px; border-radius: 15px; text-align: center;">
            <h1 style="color: white; margin: 0; font-size: 28px;">AMA</h1>
            <p style="color: white; margin: 5px 0; font-size: 16px;">Maternal Health Companion</p>
          </div>
          
          <div style="background: white; padding: 30px; border-radius: 0 0 15px 15px; box-shadow: 0 4px 6px rgba(0,0,0,0.1);">
            <h2 style="color: #4A3B6B; margin-bottom: 20px;">Welcome to AMA!</h2>
            
            <p style="color: #666; line-height: 1.6; margin-bottom: 25px;">
              Hello ${userName}
            </p>
            
            <p style="color: #666; line-height: 1.6; margin-bottom: 25px;">
              Welcome to AMA Maternal Health! Your account has been successfully created and verified. We're excited to be part of your maternal health journey.
            </p>
            
            <div style="background: #f0f8ff; border-radius: 10px; padding: 20px; margin: 25px 0;">
              <h3 style="color: #4A3B6B; margin-top: 0;">What you can do with AMA:</h3>
              <ul style="color: #666; line-height: 1.8;">
                <li>Track your pregnancy progress week by week</li>
                <li>Monitor your health metrics and symptoms</li>
                <li>Get personalized health recommendations</li>
                <li>Access emergency contact information</li>
                <li>Connect with maternal health community</li>
              </ul>
            </div>
            
            <p style="color: #666; line-height: 1.6; margin-bottom: 25px;">
              Start your journey by completing your maternal health profile in the app. Our AI-powered assistant is here to help you every step of the way.
            </p>
            
            <div style="text-align: center; margin-top: 30px;">
              <p style="color: #4A3B6B; font-weight: bold; margin-bottom: 10px;">Stay healthy and safe!</p>
              <p style="color: #666; font-size: 14px;">The AMA Maternal Health Team</p>
            </div>
            
            <div style="text-align: center; margin-top: 30px; padding-top: 20px; border-top: 1px solid #eee;">
              <p style="color: #999; font-size: 12px; margin: 0;">
                © 2024 AMA Maternal Health. All rights reserved.
              </p>
            </div>
          </div>
        </div>
      `,
    };

    try {
      if (!this.transporter) {
        console.log(`[DEV MODE] Welcome email for ${email} (disabled)`);
        return {
          success: true,
          message: 'Welcome email logged to console (email disabled)',
        };
      }

      console.log(`[EMAIL SERVICE] Sending welcome email to: ${email}`);
      const result = await this.transporter.sendMail(mailOptions);
      console.log(
        `[EMAIL SERVICE] Welcome email sent successfully! Message ID: ${result.messageId}`,
      );
      return { success: true, message: 'Welcome email sent successfully' };
    } catch (error) {
      console.error('[EMAIL SERVICE] Welcome email sending failed:', error);
      console.log(`[DEV MODE] Welcome email for ${email} (failed)`);
      return {
        success: true,
        message: 'Welcome email logged to console (email failed)',
      };
    }
  }
}
