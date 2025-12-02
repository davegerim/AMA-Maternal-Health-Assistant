const http = require('http');

const testLogin = () => {
  const data = JSON.stringify({
    email: 'kulu@gmail.com',
    password: 'password123',
  });

  const options = {
    hostname: 'localhost',
    port: 3000,
    path: '/api/auth/login',
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Content-Length': data.length,
    },
  };

  const req = http.request(options, (res) => {
    let body = '';
    res.on('data', (chunk) => {
      body += chunk;
    });
    res.on('end', () => {
      console.log('=== Login Test ===');
      console.log('Status:', res.statusCode);
      console.log('Response:', body);

      if (res.statusCode === 200) {
        console.log('✅ Login successful!');
        console.log('The login issue has been fixed!');
      } else {
        console.log('❌ Login still failing');
      }
    });
  });

  req.on('error', (e) => {
    console.error('Error:', e.message);
  });

  req.write(data);
  req.end();
};

console.log('Testing login with fixed password...');
testLogin();
