const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const dbPath = path.join(__dirname, 'ama_maternal_health.db');
console.log('Checking database at:', dbPath);

const db = new sqlite3.Database(dbPath);

const testEmail = 'mitaye@gmail.com';

// First check if user exists
db.get('SELECT * FROM user WHERE email = ?', [testEmail], (err, row) => {
  if (err) {
    console.error('Error checking user:', err);
    db.close();
    return;
  }

  if (row) {
    console.log(`Found existing user: ${testEmail}`, row);

    // Delete related records first
    db.run('DELETE FROM otp WHERE userId = ?', [row.id], function (err) {
      if (err) {
        console.error('Error deleting OTPs:', err);
      } else {
        console.log(`Deleted ${this.changes} OTP records`);
      }

      // Delete profile
      db.run(
        'DELETE FROM profile WHERE id = ?',
        [row.profileId],
        function (err) {
          if (err) {
            console.error('Error deleting profile:', err);
          } else {
            console.log(`Deleted ${this.changes} profile records`);
          }

          // Delete user
          db.run('DELETE FROM user WHERE id = ?', [row.id], function (err) {
            if (err) {
              console.error('Error deleting user:', err);
            } else {
              console.log(`Deleted ${this.changes} user records`);
            }

            console.log('✅ Test user cleanup completed');
            db.close();
          });
        },
      );
    });
  } else {
    console.log(`No existing user found for: ${testEmail}`);
    db.close();
  }
});
