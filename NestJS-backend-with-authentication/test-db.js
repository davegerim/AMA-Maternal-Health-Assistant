const sqlite3 = require('sqlite3').verbose();
const path = require('path');

console.log('Testing database connection...');

const dbPath = path.join(__dirname, 'ama_maternal_health.db');
console.log('Database path:', dbPath);

const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('❌ Error opening database:', err.message);
    return;
  }
  console.log('✅ Connected to SQLite database successfully.');
});

// Test database operations
db.serialize(() => {
  // Check if tables exist
  db.all(
    "SELECT name FROM sqlite_master WHERE type='table';",
    [],
    (err, tables) => {
      if (err) {
        console.error('❌ Error getting tables:', err.message);
        return;
      }
      console.log('\n📋 Tables in database:');
      tables.forEach((table) => {
        console.log(`  - ${table.name}`);
      });

      // Check user table specifically
      db.all('SELECT * FROM user LIMIT 5;', [], (err, users) => {
        if (err) {
          console.error('❌ Error getting users:', err.message);
          return;
        }
        console.log('\n👥 Users in database:');
        if (users.length === 0) {
          console.log('  No users found');
        } else {
          users.forEach((user) => {
            console.log(`  - ID: ${user.id}`);
            console.log(`    Email: ${user.email}`);
            console.log(`    Email Confirmed: ${user.email_confirmed}`);
            console.log(`    Role: ${user.role}`);
            console.log('    ---');
          });
        }
      });
    },
  );
});

// Close database after 5 seconds
setTimeout(() => {
  db.close((err) => {
    if (err) {
      console.error('❌ Error closing database:', err.message);
    } else {
      console.log('\n✅ Database connection closed.');
    }
  });
}, 5000);
