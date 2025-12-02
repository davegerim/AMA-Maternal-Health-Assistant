const bcrypt = require('bcrypt');
const sqlite3 = require('sqlite3').verbose();

async function resetPassword() {
  const newPassword = 'password123'; // Set a known password
  const email = 'kulu@gmail.com';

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
        console.log('Email: kulu@gmail.com');
        console.log('Password: password123');
      }
      db.close();
    },
  );
}

resetPassword().catch(console.error);
