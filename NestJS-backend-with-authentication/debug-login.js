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
    console.log('=== Login Response Details ===');
    console.log('Status Code:', res.statusCode);
    console.log('Status Message:', res.statusMessage);
    console.log('Headers:', res.headers);

    let body = '';
    res.on('data', (chunk) => {
      body += chunk;
    });
    res.on('end', () => {
      console.log('\n=== Response Body ===');
      console.log(body);

      try {
        const jsonResponse = JSON.parse(body);
        console.log('\n=== Parsed JSON ===');
        console.log(JSON.stringify(jsonResponse, null, 2));

        if (jsonResponse.data && jsonResponse.data.access_token) {
          console.log('\n✅ Login successful! JWT token received.');
        } else {
          console.log('\n❌ Login failed - no access token in response');
        }
      } catch (e) {
        console.log('\n❌ Failed to parse JSON response:', e.message);
      }
    });
  });

  req.on('error', (e) => {
    console.error('Request Error:', e.message);
  });

  req.write(data);
  req.end();
};

console.log('Testing login endpoint...');
console.log('Email: kulu@gmail.com');
console.log('Password: password123');
console.log('URL: http://localhost:3000/api/auth/login\n');

testLogin();
