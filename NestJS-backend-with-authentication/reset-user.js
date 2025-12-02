const sqlite3 = require('sqlite3').verbose();
const path = require('path');

// Database file path
const dbPath = path.join(__dirname, 'ama_maternal_health.db');

console.log('Resetting user davegerim@gmail.com...');

// Open the database
const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('Error opening database:', err.message);
    return;
  }
  console.log('Connected to the SQLite database.');
});

// Reset the user
db.serialize(() => {
  // First, find the user by email
  db.get(
    'SELECT id FROM user WHERE email = ?',
    ['davegerim@gmail.com'],
    (err, user) => {
      if (err) {
        console.error('Error finding user:', err.message);
        return;
      }

      if (!user) {
        console.log(
          'User davegerim@gmail.com not found. Ready for registration.',
        );
        db.close();
        return;
      }

      console.log('Found user with ID:', user.id);

      // Delete OTP records for this user
      db.run('DELETE FROM otp WHERE userId = ?', [user.id], function (err) {
        if (err) {
          console.error('Error deleting OTP records:', err.message);
        } else {
          console.log(
            `Deleted ${this.changes} OTP records for user ${user.id}`,
          );
        }

        // Delete profile for this user
        db.run(
          'DELETE FROM profile WHERE userId = ?',
          [user.id],
          function (err) {
            if (err) {
              console.error('Error deleting profile:', err.message);
            } else {
              console.log(
                `Deleted ${this.changes} profile records for user ${user.id}`,
              );
            }

            // Delete the user
            db.run('DELETE FROM user WHERE id = ?', [user.id], function (err) {
              if (err) {
                console.error('Error deleting user:', err.message);
              } else {
                console.log(`Deleted ${this.changes} user records`);
                console.log(
                  'User davegerim@gmail.com has been reset. Ready for new registration.',
                );
              }

              // Close the database
              db.close((err) => {
                if (err) {
                  console.error('Error closing database:', err.message);
                } else {
                  console.log('Database connection closed.');
                }
              });
            });
          },
        );
      });
    },
  );
});
