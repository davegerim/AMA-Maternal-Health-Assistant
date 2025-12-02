const bcrypt = require('bcrypt');

const hashedPassword =
  '$2b$10$nvhGE2CxzUB9BviRtrNupup9aHDv1LS/ojab/HrcFveDcFDNfD6GO';

// Test a wider range of common passwords
const testPasswords = [
  'password',
  '123456',
  'password123',
  'test123',
  'kulu123',
  'kulu',
  'admin',
  'user',
  '123456789',
  'qwerty',
  'abc123',
  'password1',
  '123123',
  'admin123',
  'root',
  'letmein',
  'welcome',
  'monkey',
  'dragon',
  'master',
  'hello',
  'freedom',
  'whatever',
  'trustno1',
  'jordan',
  'harley',
  'ranger',
  'iwantu',
  'jennifer',
  'hunter',
  'buster',
  'soccer',
  'baseball',
  'tequiero',
  'princess',
  'maggie',
  'coffee',
  'solo',
  'mike',
  'internet',
  'service',
  'canada',
  'russia',
  'jordan23',
  'eagle1',
  'shelby',
  'master1',
  'hello123',
  'freedom1',
  'whatever1',
  'qwerty123',
  'admin1',
  'user1',
  'test1',
  'demo',
  'guest',
  'login',
  'pass',
  'secret',
  '1234',
  '12345',
  '1234567',
  '12345678',
  '1234567890',
];

async function testPasswords() {
  console.log('Testing passwords for kulu@gmail.com...\n');

  for (const password of testPasswords) {
    try {
      const isValid = await bcrypt.compare(password, hashedPassword);
      console.log(
        `Password "${password}": ${isValid ? '✅ CORRECT' : '❌ Wrong'}`,
      );

      if (isValid) {
        console.log(`\n🎉 Found correct password: "${password}"`);
        return password;
      }
    } catch (error) {
      console.log(`Error testing password "${password}":`, error.message);
    }
  }

  console.log('\n❌ No matching password found in the test list');
  return null;
}

testPasswords().catch(console.error);
