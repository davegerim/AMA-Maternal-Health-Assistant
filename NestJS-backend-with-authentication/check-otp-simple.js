const sqlite3 = require('sqlite3').verbose();

const db = new sqlite3.Database('./ama_maternal_health.db');

const query = `
  SELECT u.email, o.otpcode, o.status 
  FROM user u 
  JOIN otp o ON u.id = o.userId 
  WHERE u.email = 'mitaye@gmail.com'
`;

db.all(query, (err, rows) => {
  if (err) {
    console.error('Error:', err);
  } else {
    console.log('OTP Results:', rows);
    if (rows.length > 0) {
      rows.forEach((row) => {
        console.log(
          `Email: ${row.email}, OTP: ${row.otpcode}, Status: ${row.status}`,
        );
      });
    } else {
      console.log('No OTP found for mitaye@gmail.com');
    }
  }
  db.close();
});
