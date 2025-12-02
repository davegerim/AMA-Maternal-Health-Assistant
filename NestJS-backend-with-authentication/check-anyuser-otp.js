const sqlite3 = require('sqlite3').verbose();

const db = new sqlite3.Database('./ama_maternal_health.db');

// Get the latest user and their OTP
const query = `
  SELECT u.email, o.otpcode, o.status
  FROM user u 
  JOIN otp o ON u.id = o.userId 
  WHERE u.email = 'anyuser@gmail.com'
  ORDER BY o.id DESC
  LIMIT 1
`;

db.get(query, (err, row) => {
  if (err) {
    console.error('Error:', err);
  } else if (row) {
    console.log('✅ OTP for anyuser@gmail.com:');
    console.log(`Email: ${row.email}`);
    console.log(`OTP: ${row.otpcode}`);
    console.log(`Status: ${row.status}`);
    console.log('');
    console.log('📧 This OTP should have been sent to: davegerim@gmail.com');
    console.log(
      '📧 Check your davegerim@gmail.com inbox for the verification email',
    );
  } else {
    console.log('❌ No OTP found for anyuser@gmail.com');
  }

  db.close();
});
