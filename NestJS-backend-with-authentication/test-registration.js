const fetch = (...args) => import('node-fetch').then(({default: fetch}) => fetch(...args));

async function testRegistration() {
  try {
    console.log('Testing registration endpoint...');

    const response = await fetch('http://localhost:3000/api/auth/register', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        email: 'davegerim@gmail.com',
        password: 'test123',
        fullName: 'Dave Gerim',
      }),
    });

    const data = await response.json();

    console.log('Response status:', response.status);
    console.log('Response data:', data);

    if (response.ok) {
      console.log('✅ Registration successful!');
      console.log('Check your email for OTP code.');
    } else {
      console.log('❌ Registration failed:', data.message);
    }
  } catch (error) {
    console.error('❌ Error testing registration:', error.message);
    console.log('Make sure the backend server is running on port 3000');
  }
}

// Wait a bit for server to start, then test
setTimeout(testRegistration, 3000);
