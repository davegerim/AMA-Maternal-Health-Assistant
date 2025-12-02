const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const dbPath = path.join(__dirname, 'ama_maternal_health.db');
console.log('Checking database at:', dbPath);

const db = new sqlite3.Database(dbPath);

// Check for specific users
const emailsToCheck = [
  'mitaye@gmail.com',
  'davegerim@gmail.com',
  'dawit@gmail.com',
];

emailsToCheck.forEach((email) => {
  db.get('SELECT * FROM user WHERE email = ?', [email], (err, row) => {
    if (err) {
      console.error(`Error checking ${email}:`, err);
    } else if (row) {
      console.log(`✅ Found user: ${email}`, row);
    } else {
      console.log(`❌ User not found: ${email}`);
    }
  });
});

// Check all users
db.all('SELECT id, email, email_confirmed FROM user', (err, rows) => {
  if (err) {
    console.error('Error getting all users:', err);
  } else {
    console.log('\n=== ALL USERS ===');
    rows.forEach((row) => {
      console.log(`- ${row.email} (confirmed: ${row.email_confirmed})`);
    });
  }

  db.close();
});
