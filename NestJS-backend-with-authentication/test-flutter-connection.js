const http = require('http');

console.log('=== TESTING FLUTTER CONNECTION ===');

const options = {
  hostname: 'localhost',
  port: 3000,
  path: '/api/auth/register',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
};

const postData = JSON.stringify({
  email: 'test-flutter@example.com',
  password: 'testpassword123',
  fullName: 'Test Flutter User',
});

const req = http.request(options, (res) => {
  console.log(`STATUS: ${res.statusCode}`);
  console.log(`HEADERS: ${JSON.stringify(res.headers)}`);

  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });

  res.on('end', () => {
    console.log('RESPONSE BODY:', data);
    console.log('✅ Backend is accessible from Flutter perspective');
  });
});

req.on('error', (e) => {
  console.error(`❌ PROBLEM WITH REQUEST: ${e.message}`);
});

req.write(postData);
req.end();
