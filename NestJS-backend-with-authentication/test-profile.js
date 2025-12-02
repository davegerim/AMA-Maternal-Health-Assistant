const fetch = require('node-fetch');

async function testProfileEndpoint() {
  try {
    console.log('Testing profile endpoint...');

    // First, let's test the login to get a token
    const loginResponse = await fetch('http://localhost:3000/auth/login', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        email: 'nahoo@gmail.com',
        password: 'password123', // You'll need to use the actual password
      }),
    });

    if (!loginResponse.ok) {
      console.error('Login failed:', await loginResponse.text());
      return;
    }

    const loginData = await loginResponse.json();
    console.log('Login successful');
    console.log('Token:', loginData.data.access_token);

    // Now test the profile endpoint
    const profileResponse = await fetch('http://localhost:3000/profile/me', {
      method: 'GET',
      headers: {
        Authorization: `Bearer ${loginData.data.access_token}`,
        'Content-Type': 'application/json',
      },
    });

    console.log('Profile response status:', profileResponse.status);

    if (profileResponse.ok) {
      const profileData = await profileResponse.json();
      console.log('Profile data:', profileData);
    } else {
      console.error('Profile request failed:', await profileResponse.text());
    }
  } catch (error) {
    console.error('Test failed:', error);
  }
}

testProfileEndpoint();
