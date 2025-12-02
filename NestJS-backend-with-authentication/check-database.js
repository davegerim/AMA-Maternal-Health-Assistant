const sqlite3 = require('sqlite3').verbose();
const path = require('path');

// Database file path
const dbPath = path.join(__dirname, 'ama_maternal_health.db');

console.log('Checking database at:', dbPath);

// Open the database
const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('Error opening database:', err.message);
    return;
  }
  console.log('Connected to the SQLite database.');
});

// Check if tables exist and show data
db.serialize(() => {
  // List all tables
  db.all(
    "SELECT name FROM sqlite_master WHERE type='table';",
    [],
    (err, tables) => {
      if (err) {
        console.error('Error getting tables:', err.message);
        return;
      }
      console.log('\n=== TABLES IN DATABASE ===');
      tables.forEach((table) => {
        console.log('-', table.name);
      });

      // Show data from each table
      tables.forEach((table) => {
        db.all(`SELECT * FROM ${table.name} LIMIT 5;`, [], (err, rows) => {
          if (err) {
            console.error(
              `Error getting data from ${table.name}:`,
              err.message,
            );
            return;
          }
          console.log(`\n=== DATA FROM ${table.name.toUpperCase()} ===`);
          console.log(JSON.stringify(rows, null, 2));
        });
      });
    },
  );
});

// Close the database connection after 3 seconds
setTimeout(() => {
  db.close((err) => {
    if (err) {
      console.error('Error closing database:', err.message);
    } else {
      console.log('\nDatabase connection closed.');
    }
  });
}, 3000);
