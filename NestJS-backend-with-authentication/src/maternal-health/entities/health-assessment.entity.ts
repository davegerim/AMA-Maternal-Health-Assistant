import { User } from 'src/user/entities/user.entity';
import {
  Column,
  Entity,
  JoinColumn,
  ManyToOne,
  PrimaryGeneratedColumn,
} from 'typeorm';

@Entity()
export class HealthAssessment {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column('text')
  symptoms: string;

  @Column()
  riskLevel: string; // 'Low', 'Medium', 'High'

  @Column('text')
  recommendations: string;

  @ManyToOne(() => User)
  @JoinColumn()
  user: User;

  @Column({ type: 'datetime', default: () => 'CURRENT_TIMESTAMP' })
  assessmentDate: Date;

  @Column({ type: 'datetime', default: () => 'CURRENT_TIMESTAMP' })
  createdAt: Date;
}
