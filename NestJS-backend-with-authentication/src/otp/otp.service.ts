import { Injectable } from '@nestjs/common';
import { CreateOtpDto } from './dto/create-otp.dto';
import { UpdateOtpDto } from './dto/update-otp.dto';
import { Otp } from './entities/otp.entity';
import { Repository } from 'typeorm';
import { InjectRepository } from '@nestjs/typeorm';
import { User } from 'src/user/entities/user.entity';

@Injectable()
export class OtpService {
  constructor(
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
    @InjectRepository(Otp)
    private readonly usedNumbersRepository: Repository<Otp>,
  ) {}

  async generateUniqueNumber(): Promise<number> {
    let otpcode: number;

    do {
      otpcode = Math.floor(100000 + Math.random() * 900000); // Generate a random 6-digit number
    } while (await this.usedNumbersRepository.findOne({ where: { otpcode } }));

    return otpcode;
  }

  async generateCode(userId: string): Promise<Otp> {
    console.log(`[OTP GENERATION] Generating new OTP for user: ${userId}`);
    
    // Generate a new unique number
    const uniqueNumber = await this.generateUniqueNumber();
    console.log(`[OTP GENERATION] Generated OTP: ${uniqueNumber}`);

    // Find the user by ID
    const user = await this.userRepository.findOne({
      where: { id: userId },
    });

    // If user found, expire ALL active OTPs associated with the user
    if (user) {
      const expiredCount = await this.usedNumbersRepository.update(
        { userId: user.id, status: 'active' },
        { status: 'expired' },
      );
      console.log(`[OTP GENERATION] Expired ${expiredCount.affected} old OTPs`);

      // Create a new entry for OTP
      const otp = new Otp();
      otp.otpcode = uniqueNumber;
      otp.userId = user.id;
      otp.user = user;

      // Save the new Otp entry
      const savedOtp = await this.usedNumbersRepository.save(otp);
      console.log(`[OTP GENERATION] Saved new OTP: ${savedOtp.otpcode} with status: ${savedOtp.status}`);
      return savedOtp;
    } else {
      throw new Error('User not found'); // Handle the case where user is not found
    }
  }

  async verifyOtp(userId: string, otpcode: number) {
    console.log(
      `[OTP VERIFICATION] Attempting to verify OTP: ${otpcode} for user: ${userId}`,
    );

    const otp = await this.usedNumbersRepository.findOneBy({
      otpcode: otpcode,
      userId: userId,
      status: 'active',
    });

    if (otp) {
      console.log(
        `[OTP VERIFICATION] OTP found and valid. Marking as completed.`,
      );
      otp.status = 'completed';
      await this.usedNumbersRepository.update(otp.id, otp);
      return true;
    } else {
      console.log(`[OTP VERIFICATION] OTP not found or invalid.`);
      // Let's also check what OTPs exist for this user
      const allOtps = await this.usedNumbersRepository.find({
        where: { userId: userId },
      });
      console.log(`[OTP VERIFICATION] All OTPs for user ${userId}:`, allOtps);
    }
    return false;
  }

  async create(createOtpDto: CreateOtpDto) {
    const otp = this.usedNumbersRepository.create({
      ...createOtpDto,
      userId: createOtpDto.userId,
    });
    return this.usedNumbersRepository.save(otp);
  }

  async verify(userId: string, otp: string): Promise<boolean> {
    const otpRecord = await this.usedNumbersRepository.findOne({
      where: {
        userId: userId,
        otpcode: parseInt(otp),
        status: 'active',
      },
    });

    if (otpRecord) {
      // Mark OTP as completed
      otpRecord.status = 'completed';
      await this.usedNumbersRepository.save(otpRecord);
      return true;
    }

    return false;
  }

  findAll() {
    return `This action returns all otp`;
  }

  findOne(id: number) {
    return `This action returns a #${id} otp`;
  }

  update(id: number, updateOtpDto: UpdateOtpDto) {
    return `This action updates a #${id} otp`;
  }

  remove(id: number) {
    return `This action removes a #${id} otp`;
  }
}
