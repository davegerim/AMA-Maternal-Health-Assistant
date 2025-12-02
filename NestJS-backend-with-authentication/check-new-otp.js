const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const dbPath = path.join(__dirname, 'ama_maternal_health.db');
console.log('Checking database at:', dbPath);

const db = new sqlite3.Database(dbPath);

// Get the user first
db.get(
  'SELECT * FROM user WHERE email = ?',
  ['mitaye@gmail.com'],
  (err, user) => {
    if (err) {
      console.error('Error getting user:', err);
      db.close();
      return;
    }

    if (user) {
      console.log('Found user:', user);

      // Get OTPs for this user
      db.all('SELECT * FROM otp WHERE userId = ?', [user.id], (err, otps) => {
        if (err) {
          console.error('Error getting OTPs:', err);
        } else {
          console.log('OTPs for user:', otps);

          if (otps.length > 0) {
            const activeOtp = otps.find((otp) => otp.status === 'active');
            if (activeOtp) {
              console.log('✅ ACTIVE OTP:', activeOtp.otpcode);
              console.log(
                '📧 This OTP should have been sent to: mitaye@gmail.com',
              );
            } else {
              console.log('❌ No active OTP found');
            }
          } else {
            console.log('❌ No OTPs found for this user');
          }
        }

        db.close();
      });
    } else {
      console.log('❌ User not found');
      db.close();
    }
  },
);
