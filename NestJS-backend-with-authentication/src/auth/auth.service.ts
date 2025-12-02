/* eslint-disable prettier/prettier */
import {
  BadRequestException,
  Injectable,
  ConflictException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ProfileService } from 'src/profile/profile.service';

import { UserResponsePayload } from './dtos/response/user-response-payload.reponse.dto';
import * as bcrypt from 'bcrypt';
import { UserRoleType } from 'src/user/enums/user-role.enum';
import { User } from 'src/user/entities/user.entity';
import { UserService } from 'src/user/user.service';
import { OtpService } from 'src/otp/otp.service';
import { EmailService } from 'src/email/email.service';
import { CreateProfileOnlyDto } from 'src/profile/dto/create-profile-only.dto';

@Injectable()
export class AuthService {
  constructor(
    private usersService: UserService,
    private jwtService: JwtService,
    private otpService: OtpService,
    private emailService: EmailService,
    private profileService: ProfileService,
  ) {}

  async validateUser(username: string, pass: string) {
    console.log(`[LOGIN] Attempting to validate user: ${username}`);
    const user = await this.usersService.findOne(username);

    if (!user) {
      console.log(`[LOGIN] User not found: ${username}`);
      return null;
    }

    console.log(
      `[LOGIN] User found: ${user.email}, email_confirmed: ${user.email_confirmed}`,
    );

    // Temporarily allow login even if email is not confirmed for testing
    // TODO: Remove this after fixing the email verification flow
    if (!user.email_confirmed) {
      console.log(
        `[LOGIN] Email not confirmed for user: ${username}, but allowing login for testing`,
      );
      // Don't return null here - continue with password check
    }

    // Check password
    const isPasswordValid = await bcrypt.compare(pass, user.password);
    console.log(`[LOGIN] Password validation result: ${isPasswordValid}`);

    if (isPasswordValid) {
      const { password, ...result } = user;
      return result;
    }

    return null;
  }

  async login(user: User) {
    console.log({ user });
    let getMyBranches: any;

    if (user)
      switch (user.role) {
        case UserRoleType.ADMINISTRATOR:
          break;
        case UserRoleType.USER:
          break;

        // getMyBranches = await this.employeeService.GetMyBranches(
        //   user?.profile?.id,
        // );

        default:
          throw new BadRequestException('Role is not found');
      }

    // Get user profile data
    const profile = await this.profileService.findOneByUserId(user.id);

    const payload: UserResponsePayload = {
      email: user.email,
      sub: user.id,
      role: user.role,
      pwdChangeRequired: user.pwd_change_required,
      id: user.id,
      emailChangeRequired: user.email_change_required,
    };

    return {
      data: {
        role: payload.role,
        email: payload.email,
        access_token: this.jwtService.sign(payload),
        pwdChangeRequired: payload.pwdChangeRequired,
        id: payload.id,
        emailChangeRequired: payload.emailChangeRequired,
        getMyBranches: getMyBranches,
        profile: profile
          ? {
              fullName: profile.fullName,
              userName: profile.userName,
            }
          : null,

      },
    };
  }



  async me(token: string) {
    const defaultReturnObject = { authenticated: false, user: null };
    const user = this.jwtService.verify(token);

    if (!user) {
      return {
        status: 400,
        postMessage: user,
      };
    }
    return { authenticated: true, user: user };
  }

  async register(email: string, password: string, fullName: string) {
    try {
      // Check if user already exists
      const existingUser = await this.usersService.findOne(email);
      if (existingUser) {
        throw new ConflictException('User with this email already exists');
      }

      // Hash password
      const hashedPassword = await bcrypt.hash(password, 10);

      // Create user
      const user = await this.usersService.create({
        email,
        password: hashedPassword,
        role: UserRoleType.USER,
        email_confirmed: false,
      });

      // Create profile
      const profileData: CreateProfileOnlyDto = {
        fullName,
        userName: email.split('@')[0], // Use email prefix as username
      };
      await this.profileService.createProfile(profileData, user.id);

      // Generate OTP using the OTP service
      const otpRecord = await this.otpService.generateCode(user.id);
      const otp = otpRecord.otpcode.toString();

      // Send OTP email (this will work even without email credentials in dev mode)
      await this.emailService.sendOTPEmail(email, otp, fullName);

      return {
        message:
          'Registration successful. Please check your email for verification code.',
        userId: user.id,
      };
    } catch (error) {
      console.error('Registration error:', error);
      if (error instanceof ConflictException) {
        throw error;
      }
      throw new BadRequestException('Registration failed. Please try again.');
    }
  }

  async verifyEmail(userId: string, otp: string) {
    console.log(
      `[EMAIL VERIFICATION] Verifying OTP for user: ${userId}, OTP: ${otp}`,
    );

    const isValidOTP = await this.otpService.verifyOtp(userId, parseInt(otp));

    if (!isValidOTP) {
      console.log(`[EMAIL VERIFICATION] Invalid OTP for user: ${userId}`);
      throw new BadRequestException('Invalid or expired OTP');
    }

    console.log(
      `[EMAIL VERIFICATION] OTP valid, updating user email_confirmed status`,
    );

    // Update user email confirmation status
    await this.usersService.update(userId, { email_confirmed: true });

    console.log(
      `[EMAIL VERIFICATION] User email_confirmed status updated to true`,
    );

    // Send welcome email
    const user = await this.usersService.findById(userId);
    const profile = await this.profileService.findOneByUserId(userId);

    await this.emailService.sendWelcomeEmail(user.email, profile.fullName);

    console.log(
      `[EMAIL VERIFICATION] Email verification completed successfully for user: ${user.email}`,
    );

    return {
      message: 'Email verified successfully. Welcome to AMA!',
    };
  }

  async resendOTP(email: string) {
    const user = await this.usersService.findOne(email);
    if (!user) {
      throw new BadRequestException('User not found');
    }

    if (user.email_confirmed) {
      throw new BadRequestException('Email is already verified');
    }

    // Generate new OTP using the OTP service
    const otpRecord = await this.otpService.generateCode(user.id);
    const otp = otpRecord.otpcode.toString();

    // Send OTP email
    const profile = await this.profileService.findOneByUserId(user.id);
    await this.emailService.sendOTPEmail(user.email, otp, profile.fullName);

    return {
      message: 'OTP resent successfully. Please check your email.',
    };
  }

  async testUserLookup(email: string) {
    return await this.usersService.findOne(email);
  }
}
