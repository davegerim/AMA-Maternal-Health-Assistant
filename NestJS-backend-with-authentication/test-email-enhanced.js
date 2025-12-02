const nodemailer = require('nodemailer');

// Test email configuration
const emailUser = 'davegerim@gmail.com';
const emailPassword = 'cstk hreg wdll dbmz';

console.log('=== ENHANCED EMAIL TEST ===');
console.log('Email User:', emailUser);
console.log(
  'Email Password:',
  emailPassword ? '***configured***' : 'NOT CONFIGURED',
);

// Create transporter with enhanced options
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: emailUser,
    pass: emailPassword,
  },
  // Add additional options for better reliability
  secure: true,
  port: 465,
  tls: {
    rejectUnauthorized: false,
  },
});

// Test email
const mailOptions = {
  from: emailUser,
  to: 'davegerim@gmail.com',
  subject: 'AMA Test Email - Enhanced Test',
  text: 'This is an enhanced test email from AMA Maternal Health',
  html: `
    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;">
      <div style="background: linear-gradient(135deg, #4A3B6B, #D4A574); padding: 30px; border-radius: 15px; text-align: center;">
        <h1 style="color: white; margin: 0; font-size: 28px;">AMA</h1>
        <p style="color: white; margin: 5px 0; font-size: 16px;">Maternal Health Companion</p>
      </div>
      
      <div style="background: white; padding: 30px; border-radius: 0 0 15px 15px; box-shadow: 0 4px 6px rgba(0,0,0,0.1);">
        <h2 style="color: #4A3B6B; margin-bottom: 20px;">Enhanced Email Test</h2>
        
        <p style="color: #666; line-height: 1.6; margin-bottom: 25px;">
          This is an enhanced test email to verify email configuration.
        </p>
        
        <div style="background: #f8f9fa; border: 2px solid #4A3B6B; border-radius: 10px; padding: 20px; text-align: center; margin: 25px 0;">
          <h1 style="color: #4A3B6B; font-size: 32px; margin: 0; letter-spacing: 5px; font-weight: bold;">TEST123</h1>
        </div>
        
        <p style="color: #666; line-height: 1.6; margin-bottom: 25px;">
          If you receive this email, the email configuration is working correctly.
        </p>
        
        <div style="text-align: center; margin-top: 30px; padding-top: 20px; border-top: 1px solid #eee;">
          <p style="color: #999; font-size: 12px; margin: 0;">
            © 2024 AMA Maternal Health. All rights reserved.
          </p>
        </div>
      </div>
    </div>
  `,
};

console.log('Attempting to send enhanced test email...');

// First verify the transporter
transporter.verify((error, success) => {
  if (error) {
    console.error('❌ Transporter verification failed:', error);
    console.log('\nPossible solutions:');
    console.log('1. Check if the app password is correct');
    console.log('2. Enable 2-factor authentication on Gmail');
    console.log('3. Generate a new app password');
    console.log('4. Check Gmail security settings');
    console.log('5. Try using OAuth2 instead of app password');
  } else {
    console.log('✅ Transporter verified successfully');

    // Now send the email
    transporter.sendMail(mailOptions, (error, info) => {
      if (error) {
        console.error('❌ Email sending failed:', error);
        console.error('Error details:', {
          code: error.code,
          command: error.command,
          response: error.response,
          responseCode: error.responseCode,
        });
        console.log('\nPossible solutions:');
        console.log('1. Check if the app password is correct');
        console.log('2. Enable 2-factor authentication on Gmail');
        console.log('3. Generate a new app password');
        console.log('4. Check Gmail security settings');
        console.log('5. Try using OAuth2 instead of app password');
      } else {
        console.log('✅ Email sent successfully!');
        console.log('Message ID:', info.messageId);
        console.log('Response:', info.response);
      }
    });
  }
});
