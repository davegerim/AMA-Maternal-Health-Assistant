const fetch = (...args) =>
  import('node-fetch').then(({ default: fetch }) => fetch(...args));

async function testNewRegistration() {
  try {
    console.log('🧪 Testing registration with new email...');

    // Use a different email that doesn't exist in the database
    const testEmail = 'testuser123@gmail.com';

    const response = await fetch('http://localhost:3000/api/auth/register', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        email: testEmail,
        password: 'test123',
        fullName: 'Test User',
      }),
    });

    const data = await response.json();
    console.log('Response status:', response.status);
    console.log('Response data:', data);

    if (response.ok) {
      console.log('✅ Registration successful!');
      console.log('Check the server console for OTP code.');
      console.log('User ID:', data.userId);
    } else {
      console.log('❌ Registration failed:', data.message);
    }
  } catch (error) {
    console.error('❌ Error testing registration:', error.message);
    console.log('Make sure the backend server is running on port 3000');
  }
}

// Wait 5 seconds for server to start
setTimeout(testNewRegistration, 5000);
