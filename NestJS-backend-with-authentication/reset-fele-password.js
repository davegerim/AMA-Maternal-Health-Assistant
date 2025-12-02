const bcrypt = require('bcrypt');
const sqlite3 = require('sqlite3').verbose();

async function resetFelePassword() {
  const newPassword = '123456'; // Set the password to what the user is trying
  const email = 'fele@gmail.com';

  // Hash the new password
  const hashedPassword = await bcrypt.hash(newPassword, 10);

  console.log('Resetting password for:', email);
  console.log('New password:', newPassword);
  console.log('Hashed password:', hashedPassword);

  // Update the database
  const db = new sqlite3.Database('ama_maternal_health.db');

  db.run(
    'UPDATE user SET password = ? WHERE email = ?',
    [hashedPassword, email],
    function (err) {
      if (err) {
        console.error('Error updating password:', err.message);
      } else {
        console.log('✅ Password updated successfully!');
        console.log('Rows affected:', this.changes);
        console.log('\nYou can now login with:');
        console.log('Email: fele@gmail.com');
        console.log('Password: 123456');
      }
      db.close();
    },
  );
}

resetFelePassword().catch(console.error);
