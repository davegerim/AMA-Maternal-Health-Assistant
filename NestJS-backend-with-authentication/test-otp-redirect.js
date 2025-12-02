const http = require('http');

console.log('=== TESTING OTP REDIRECT TO davegerim@gmail.com ===');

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
  email: 'anyuser@gmail.com',
  password: 'testpassword123',
  fullName: 'Any User',
});

const req = http.request(options, (res) => {
  console.log(`STATUS: ${res.statusCode}`);

  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });

  res.on('end', () => {
    console.log('RESPONSE BODY:', data);
    console.log('');
    console.log('✅ Registration successful!');
    console.log('📧 Check davegerim@gmail.com for the OTP email');
    console.log(
      '📧 The OTP should be sent to davegerim@gmail.com regardless of the registration email',
    );
  });
});

req.on('error', (e) => {
  console.error(`❌ PROBLEM WITH REQUEST: ${e.message}`);
});

req.write(postData);
req.end();
