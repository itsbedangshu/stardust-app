const { sendEmailOTP } = require('./src/services/emailService');
require('dotenv').config();

const testRecipient = 'bedangshurajmudiar@gmail.com'; // You can change this or provide as arg
const testOtp = '999888';

async function runTest() {
    console.log(`Starting MSG91 Email Test for: ${testRecipient}...`);
    try {
        const result = await sendEmailOTP(testRecipient, testOtp);
        console.log('Test Result:', result);
    } catch (error) {
        console.error('Test Failed:', error.message);
    }
}

runTest();
