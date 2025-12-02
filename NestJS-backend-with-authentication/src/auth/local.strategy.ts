import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { Strategy } from 'passport-local';
// import { UserRoleType } from 'src/users/enums/user-role.enum';
import { AuthService } from './auth.service';

@Injectable()
export class LocalStrategy extends PassportStrategy(Strategy) {
  constructor(private authService: AuthService) {
    super({
      usernameField: 'email',
      passwordField: 'password',
    });
  }

  async validate(username: string, password: string) {
    console.log(`[LOCAL STRATEGY] Validating user with email: ${username}`);

    const user = await this.authService.validateUser(username, password);

    if (!user) {
      console.log(`[LOCAL STRATEGY] User validation failed for: ${username}`);
      throw new UnauthorizedException();
    }

    console.log(`[LOCAL STRATEGY] User validation successful for: ${username}`);
    return user;
  }
}
