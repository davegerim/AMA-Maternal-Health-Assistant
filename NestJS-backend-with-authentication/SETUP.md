# AMA Maternal Health Backend Setup

## Quick Start

1. **Install Dependencies**

   ```bash
   npm install
   ```

2. **Start the Backend**

   ```bash
   npm run start:dev
   ```

3. **Test the API**
   - Health check: `GET http://localhost:3000/api/health`
   - Swagger docs: `http://localhost:3000/api`

## Environment Configuration

The backend uses `src/config/development.env` for configuration. Key variables:

```env
# JWT
JWT_SECRET=dev-secret-key-change-in-production

# Email (optional for development)
EMAIL_USER=your-email@gmail.com
EMAIL_PASSWORD=your-app-password
```

## Database

- Uses SQLite for development (no setup required)
- Database file: `ama_maternal_health.db` (auto-created)
- Tables are auto-created with `synchronize: true`

## API Endpoints

- `POST /api/auth/register` - User registration
- `POST /api/auth/login` - User login
- `POST /api/auth/verify-email` - Email verification
- `POST /api/auth/resend-otp` - Resend OTP
- `GET /api/health` - Health check

## Development Notes

- Email sending is optional in development mode
- OTP codes are logged to console when email is disabled
- No database setup required - SQLite is used automatically
