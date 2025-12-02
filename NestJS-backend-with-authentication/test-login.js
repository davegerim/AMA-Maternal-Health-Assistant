const http = require('http');

// Test login with kulu@gmail.com
const testLogin = (email, password) => {
  const data = JSON.stringify({ email, password });
  
  const options = {
    hostname: 'localhost',
    port: 3000,
    path: '/api/auth/login',
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Content-Length': data.length
    }
  };

  const req = http.request(options, (res) => {
    let body = '';
    res.on('data', (chunk) => {
      body += chunk;
    });
    res.on('end', () => {
      console.log(`\n=== Login Test for ${email} ===`);
      console.log('Status:', res.statusCode);
      console.log('Response:', body);
      
      if (res.statusCode === 200) {
        console.log('✅ Login successful!');
      } else {
        console.log('❌ Login failed');
      }
    });
  });

  req.on('error', (e) => {
    console.error('Error:', e.message);
  });

  req.write(data);
  req.end();
};

// Test with common passwords
const passwords = ['password', '123456', 'test123', 'kulu123', 'kulu'];
const email = 'kulu@gmail.com';

console.log('Testing login for:', email);
console.log('Testing passwords:', passwords);

// Test each password
passwords.forEach((password, index) => {
  setTimeout(() => {
    testLogin(email, password);
  }, index * 1000); // Wait 1 second between tests
}); 