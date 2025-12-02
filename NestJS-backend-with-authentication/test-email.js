const nodemailer = require('nodemailer');

// Test email configuration
const emailUser = 'davegerim@gmail.com';
const emailPassword = 'cstk hreg wdll dbmz';

console.log('Testing email configuration...');
console.log('Email User:', emailUser);
console.log(
  'Email Password:',
  emailPassword ? '***configured***' : 'NOT CONFIGURED',
);

// Create transporter
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: emailUser,
    pass: emailPassword,
  },
});

// Test email
const mailOptions = {
  from: emailUser,
  to: 'davegerim@gmail.com',
  subject: 'AMA Test Email',
  text: 'This is a test email from AMA Maternal Health',
  html: '<h1>Test Email</h1><p>This is a test email from AMA Maternal Health</p>',
};

console.log('Attempting to send test email...');

transporter.sendMail(mailOptions, (error, info) => {
  if (error) {
    console.error('Email sending failed:', error);
    console.log('\nPossible solutions:');
    console.log('1. Check if the app password is correct');
    console.log('2. Enable 2-factor authentication on Gmail');
    console.log('3. Generate a new app password');
    console.log('4. Check Gmail security settings');
  } else {
    console.log('Email sent successfully!');
    console.log('Message ID:', info.messageId);
  }
});
