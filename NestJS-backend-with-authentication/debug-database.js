const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const dbPath = path.join(__dirname, 'ama_maternal_health.db');

console.log('🔍 Debugging Database...');
console.log('Database path:', dbPath);

const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('❌ Error opening database:', err.message);
    return;
  }
  console.log('✅ Connected to the database.');
});

// Check if tables exist
db.all(
  "SELECT name FROM sqlite_master WHERE type='table';",
  [],
  (err, tables) => {
    if (err) {
      console.error('❌ Error checking tables:', err.message);
      return;
    }
    console.log('\n📋 Available tables:');
    tables.forEach((table) => {
      console.log(`  - ${table.name}`);
    });

    // Check users table
    db.all('SELECT * FROM user;', [], (err, users) => {
      if (err) {
        console.error('❌ Error reading users:', err.message);
      } else {
        console.log('\n👥 Users in database:');
        if (users.length === 0) {
          console.log('  No users found');
        } else {
          users.forEach((user) => {
            console.log(
              `  - ID: ${user.id}, Email: ${user.email}, Confirmed: ${user.email_confirmed}, Created: ${user.created_at}`,
            );
          });
        }
      }

      // Check OTP table
      db.all('SELECT * FROM otp;', [], (err, otps) => {
        if (err) {
          console.error('❌ Error reading OTPs:', err.message);
        } else {
          console.log('\n🔐 OTPs in database:');
          if (otps.length === 0) {
            console.log('  No OTPs found');
          } else {
            otps.forEach((otp) => {
              console.log(
                `  - ID: ${otp.id}, UserID: ${otp.userId}, Code: ${otp.otpcode}, Status: ${otp.status}, Created: ${otp.created_at}`,
              );
            });
          }
        }

        // Check profiles table
        db.all('SELECT * FROM profile;', [], (err, profiles) => {
          if (err) {
            console.error('❌ Error reading profiles:', err.message);
          } else {
            console.log('\n👤 Profiles in database:');
            if (profiles.length === 0) {
              console.log('  No profiles found');
            } else {
              profiles.forEach((profile) => {
                console.log(
                  `  - ID: ${profile.id}, UserID: ${profile.userId}, Name: ${profile.fullName}, Username: ${profile.userName}`,
                );
              });
            }
          }

          // Close database
          db.close((err) => {
            if (err) {
              console.error('❌ Error closing database:', err.message);
            } else {
              console.log('\n✅ Database connection closed.');
            }
          });
        });
      });
    });
  },
);
