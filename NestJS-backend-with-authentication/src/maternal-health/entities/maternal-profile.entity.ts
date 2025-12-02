import { User } from 'src/user/entities/user.entity';
import {
  Column,
  Entity,
  JoinColumn,
  OneToOne,
  PrimaryGeneratedColumn,
} from 'typeorm';

@Entity()
export class MaternalProfile {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  userType: string; // 'pregnant_woman' or 'chw'

  @Column()
  age: number;

  @Column('real')
  weight: number;

  @Column()
  systolicBP: number;

  @Column()
  diastolicBP: number;

  @Column('text')
  healthIssues: string;

  @Column()
  emergencyContact: string;

  @Column()
  location: string;

  @Column({ nullable: true })
  lastPeriodDate: Date;

  @Column({ nullable: true })
  conceptionDate: Date;

  @Column()
  dueDate: Date;

  @Column()
  currentWeek: number;

  @OneToOne(() => User)
  @JoinColumn()
  user: User;

  @Column({ type: 'datetime', default: () => 'CURRENT_TIMESTAMP' })
  createdAt: Date;

  @Column({ type: 'datetime', default: () => 'CURRENT_TIMESTAMP' })
  updatedAt: Date;
}
