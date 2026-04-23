const axios = require('axios');
require('dotenv').config();

/**
 * MSG91 Email API v5 Implementation
 * 
 * FREE VERSION: Uses the 'html' field to send full email content.
 * PREMIUM VERSION: Can use 'template_id' for better deliverability and easier management.
 */

const MSG91_EMAIL_URL = 'https://control.msg91.com/api/v5/email/send';

/**
 * Sends an OTP email using MSG91 Template
 */
const sendEmailOTP = async (to, otp) => {
    if (!to || !otp) {
        throw new Error('Recipient email and OTP are required');
    }

    const templateId = process.env.MSG91_OTP_TEMPLATE_ID;

    // Fallback if template ID is not set
    if (!templateId) {
        console.warn('⚠️ [MSG91 EMAIL]: Template ID missing. Using raw HTML fallback.');
        const brandedHtml = `
            <div style="font-family: sans-serif; max-width: 600px; margin: auto; padding: 30px; border: 1px solid #e2e8f0; border-radius: 16px; background: #ffffff;">
                <div style="text-align: center; margin-bottom: 30px;">
                    <h1 style="color: #6366f1; margin: 0; font-size: 28px; font-weight: 900; letter-spacing: -0.025em;">STARDUST</h1>
                </div>
                <div style="background: #f8fafc; padding: 24px; text-align: center; border-radius: 12px;">
                    <span style="font-size: 32px; font-weight: 900; letter-spacing: 8px;">${otp}</span>
                </div>
            </div>
        `;
        return await sendEmail(to, 'Stardust Vault - Verification Code', brandedHtml);
    }

    // Official Template Implementation
    const fromEmail = process.env.MSG91_EMAIL_FROM;
    const domain = fromEmail.includes('@') ? fromEmail.split('@')[1] : null;

    const payload = {
        "template_id": templateId,
        "recipients": [
            {
                "to": [{ "email": to }],
                "variables": {
                    "otp": otp
                }
            }
        ],
        "from": { 
            "name": process.env.MSG91_SENDER_NAME || "Stardust Vault", 
            "email": fromEmail 
        },
        "domain": domain
    };

    try {
        const response = await axios.post(MSG91_EMAIL_URL, payload, {
            headers: {
                'authkey': process.env.MSG91_AUTH_KEY,
                'Content-Type': 'application/json'
            }
        });
        console.log('✅ [MSG91 TEMPLATE EMAIL SENT]:', response.data);
        return { success: true, data: response.data };
    } catch (error) {
        console.error('❌ [MSG91 TEMPLATE ERROR]:', error.response?.data || error.message);
        throw error;
    }
};

/**
 * Generic Email Sender using MSG91 API
 */
const sendEmail = async (to, subject, html) => {
    if (!process.env.MSG91_AUTH_KEY) {
        console.warn('⚠️ [MSG91 EMAIL]: Auth Key missing. Check .env');
        return { success: false, message: 'Auth key missing' };
    }

    /* 
    ===========================================================================
    PREMIUM VERSION UPGRADE PATH (Commented Out for Free Version)
    ===========================================================================
    If you upgrade to a plan that supports "Handle Bars", you should NOT send 
    the 'html' field. Instead, create a template in MSG91 and use:

    const payload = {
        "to": [{ "email": to }],
        "from": { 
            "name": process.env.MSG91_SENDER_NAME || "Stardust Vault", 
            "email": process.env.MSG91_EMAIL_FROM 
        },
        "template_id": "your_template_id_here",
        "variables": {
            "otp": "123456",
            "user_name": "John Doe"
        }
    };
    ===========================================================================
    */

    const fromEmail = process.env.MSG91_EMAIL_FROM;
    const domain = fromEmail.includes('@') ? fromEmail.split('@')[1] : null;

    const payload = {
        "recipients": [
            {
                "to": [{ "email": to }]
            }
        ],
        "from": { 
            "name": process.env.MSG91_SENDER_NAME || "Stardust Vault", 
            "email": fromEmail 
        },
        "domain": domain,
        "subject": subject,
        "body": {
            "type": "text/html",
            "data": html
        }
    };

    try {
        const response = await axios.post(MSG91_EMAIL_URL, payload, {
            headers: {
                'authkey': process.env.MSG91_AUTH_KEY,
                'Content-Type': 'application/json'
            }
        });

        console.log('✅ [MSG91 EMAIL SENT]:', response.data);
        return { success: true, data: response.data };
    } catch (error) {
        console.error('❌ [MSG91 EMAIL ERROR]:', error.response?.data || error.message);
        throw error;
    }
};

/**
 * Sends Nominee Appointment notification
 */
const sendNomineeAppointment = async (to, nomineeName, userName) => {
    const payload = {
        "template_id": process.env.MSG91_NOMINEE_APPOINTED_ID,
        "recipients": [{ "to": [{ "email": to }], "variables": { "nominee_name": nomineeName, "user_name": userName } }],
        "from": { "name": process.env.MSG91_SENDER_NAME, "email": process.env.MSG91_EMAIL_FROM },
        "domain": process.env.MSG91_EMAIL_FROM.split('@')[1]
    };
    return await axios.post(MSG91_EMAIL_URL, payload, { headers: { 'authkey': process.env.MSG91_AUTH_KEY, 'Content-Type': 'application/json' } });
};

/**
 * Sends Pulse Check (Inactivity Reminder)
 */
const sendPulseCheck = async (to, userName) => {
    const payload = {
        "template_id": process.env.MSG91_PULSE_CHECK_ID,
        "recipients": [{ "to": [{ "email": to }], "variables": { "user_name": userName } }],
        "from": { "name": process.env.MSG91_SENDER_NAME, "email": process.env.MSG91_EMAIL_FROM },
        "domain": process.env.MSG91_EMAIL_FROM.split('@')[1]
    };
    return await axios.post(MSG91_EMAIL_URL, payload, { headers: { 'authkey': process.env.MSG91_AUTH_KEY, 'Content-Type': 'application/json' } });
};

/**
 * Sends Claim Approved notification to Nominee
 */
const sendClaimApproved = async (to, nomineeName, ownerName, securityCode) => {
    const payload = {
        "template_id": process.env.MSG91_SUCCESSION_APPROVED_ID,
        "recipients": [{ 
            "to": [{ "email": to }], 
            "variables": { 
                "nominee_name": nomineeName, 
                "owner_name": ownerName,
                "security_code": securityCode
            } 
        }],
        "from": { "name": process.env.MSG91_SENDER_NAME, "email": process.env.MSG91_EMAIL_FROM },
        "domain": process.env.MSG91_EMAIL_FROM.split('@')[1]
    };
    return await axios.post(MSG91_EMAIL_URL, payload, { headers: { 'authkey': process.env.MSG91_AUTH_KEY, 'Content-Type': 'application/json' } });
};

/**
 * Sends Claim Initiation (Request Proof) to Nominee
 */
const sendClaimInitiation = async (to, nomineeName, ownerName, verificationUrl) => {
    const fromEmail = process.env.MSG91_EMAIL_FROM;
    const domain = fromEmail && fromEmail.includes('@') ? fromEmail.split('@')[1] : 'stardustlab.xyz';
    
    const payload = {
        "template_id": process.env.MSG91_CLAIM_INITIATE_ID,
        "recipients": [{ 
            "to": [{ "email": to }], 
            "variables": { 
                "nominee_name": nomineeName, 
                "owner_name": ownerName,
                "verification_url": verificationUrl
            } 
        }],
        "from": { "name": process.env.MSG91_SENDER_NAME, "email": fromEmail },
        "domain": domain
    };
    return await axios.post(MSG91_EMAIL_URL, payload, { headers: { 'authkey': process.env.MSG91_AUTH_KEY, 'Content-Type': 'application/json' } });
};

/**
 * Sends Final Succession Completed notification
 */
const sendSuccessionFinalized = async (to, nomineeName, completionDate) => {
    const payload = {
        "template_id": process.env.MSG91_SUCCESSION_DONE_ID,
        "recipients": [{ "to": [{ "email": to }], "variables": { "nominee_name": nomineeName, "completion_date": completionDate } }],
        "from": { "name": process.env.MSG91_SENDER_NAME, "email": process.env.MSG91_EMAIL_FROM },
        "domain": process.env.MSG91_EMAIL_FROM.split('@')[1]
    };
    return await axios.post(MSG91_EMAIL_URL, payload, { headers: { 'authkey': process.env.MSG91_AUTH_KEY, 'Content-Type': 'application/json' } });
};

module.exports = { 
    sendEmailOTP, 
    sendEmail, 
    sendNomineeAppointment, 
    sendPulseCheck, 
    sendClaimInitiation,
    sendClaimApproved, 
    sendSuccessionFinalized 
};
