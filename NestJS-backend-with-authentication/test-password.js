const bcrypt = require('bcrypt');

const hashedPassword =
  '$2b$10$nvhGE2CxzUB9BviRtrNupup9aHDv1LS/ojab/HrcFveDcFDNfD6GO';

// Test common passwords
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
];

async function testPasswords() {
  console.log('Testing passwords for kulu@gmail.com...\n');

  for (const password of testPasswords) {
    const isValid = await bcrypt.compare(password, hashedPassword);
    console.log(`Password "${password}": ${isValid ? 'CORRECT' : 'Wrong'}`);

    if (isValid) {
      console.log(`Found correct password: "${password}"`);
      break;
    }
  }
}

testPasswords().catch(console.error);
