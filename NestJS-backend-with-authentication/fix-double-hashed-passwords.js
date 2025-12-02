const bcrypt = require('bcrypt');
const sqlite3 = require('sqlite3').verbose();

async function fixDoubleHashedPasswords() {
  console.log('Fixing double-hashed passwords...');
  
  const db = new sqlite3.Database('ama_maternal_health.db');
  
  // Get all users
  db.all('SELECT id, email, password FROM user', [], async (err, users) => {
    if (err) {
      console.error('Error getting users:', err.message);
      db.close();
      return;
    }
    
    console.log(`Found ${users.length} users to check`);
    
    for (const user of users) {
      console.log(`\nChecking user: ${user.email}`);
      
      // Test common passwords to see if they work
      const commonPasswords = ['123456', 'password', 'password123', 'test123'];
      let foundPassword = null;
      
      for (const password of commonPasswords) {
        const isValid = await bcrypt.compare(password, user.password);
        if (isValid) {
          foundPassword = password;
          console.log(`✅ Password found: ${password}`);
          break;
        }
      }
      
      if (foundPassword) {
        // This user has a working password, no need to fix
        console.log(`User ${user.email} has working password: ${foundPassword}`);
        continue;
      }
      
      // Try to fix by testing if it's double-hashed
      console.log(`Attempting to fix double-hashed password for ${user.email}`);
      
      for (const password of commonPasswords) {
        // Try to double-hash the password to see if it matches
        const singleHash = await bcrypt.hash(password, 10);
        const isValid = await bcrypt.compare(singleHash, user.password);
        
        if (isValid) {
          console.log(`✅ Found double-hashed password: ${password}`);
          console.log(`Fixing by storing single hash...`);
          
          // Store the single hash
          const newHash = await bcrypt.hash(password, 10);
          
          db.run(
            'UPDATE user SET password = ? WHERE id = ?',
            [newHash, user.id],
            function(updateErr) {
              if (updateErr) {
                console.error(`Error updating ${user.email}:`, updateErr.message);
              } else {
                console.log(`✅ Fixed password for ${user.email}`);
              }
            }
          );
          break;
        }
      }
    }
    
    // Close database after processing all users
    setTimeout(() => {
      db.close();
      console.log('\n✅ Password fixing completed!');
    }, 2000);
  });
}

fixDoubleHashedPasswords().catch(console.error); 