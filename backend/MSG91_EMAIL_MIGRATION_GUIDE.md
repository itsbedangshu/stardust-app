# 📧 Official Migration Guide: Amazon SES to MSG91 v5
**Project:** Stardust Secure Digital Legacy
**Date:** April 23, 2026
**Status:** Implementation Ready

---

## 1. Introduction
This document provides the technical requirements and step-by-step instructions for transitioning the Stardust backend email service from Amazon SES to MSG91. This change improves template manageability, reduces delivery latency, and centralizes our communication stack.

## 2. Technical Architecture
The migration moves from an SMTP-based protocol (SES) to a RESTful API protocol (MSG91 v5).

- **API Endpoint:** `https://control.msg91.com/api/v5/email/send`
- **Method:** `POST`
- **Authentication:** Header-based (`authkey`)
- **Payload Format:** JSON

## 3. Environment Configuration (.env)
The web team must ensure the following environment variables are present in the production environment. These replace the old `AWS_SES` and `SMTP` variables.

```env
# MSG91 CORE
MSG91_AUTH_KEY=51251AdKsHapdCD2469badd94P1  # Current Production Key

# SENDER INFO
MSG91_EMAIL_FROM="vault@stardustlab.xyz"
MSG91_SENDER_NAME="Stardust Vault"

# TEMPLATE MAPPING (CRITICAL)
MSG91_OTP_TEMPLATE_ID=otp_template_31
MSG91_NOMINEE_APPOINTED_ID=succession_notification
MSG91_PULSE_CHECK_ID=user_active_mail
MSG91_SUCCESSION_APPROVED_ID=succession_approved
MSG91_SUCCESSION_DONE_ID=successor_active
```

## 4. MSG91 Dashboard Requirements
Before the code can function, the following configurations must be manually completed in the MSG91 control panel:

### A. Domain Verification
1. Navigate to **Email > Domain Settings**.
2. Verify `stardustlab.xyz`.
3. **Connections:** You MUST go to the 'Connections' tab and explicitly link the `stardustlab.xyz` domain to the **Email** product. If this is skipped, the API will return a 422 error.

### B. Template Setup
All templates must be created in the **HTML Editor**. 
- **Variable Syntax:** Use double curly braces `{{variable}}`. Do NOT use `${variable}`.
- **Approval:** Every template must be submitted for approval. Approval usually takes 10-30 minutes during business hours.

---

## 5. Detailed Template Specifications

### Template 1: OTP Verification
- **ID:** `otp_template_31`
- **Variables:** `{{otp}}`
- **Purpose:** Login and Registration.

### Template 2: Nominee Appointment
- **ID:** `succession_notification`
- **Variables:** `{{nominee_name}}`, `{{user_name}}`
- **Content:** Informs the nominee they have been chosen. Includes links to `stardustlab.xyz`.

### Template 3: Pulse Check
- **ID:** `user_active_mail`
- **Variables:** `{{user_name}}`
- **Purpose:** Sent to users every 3 weeks to confirm they are alive and active.

### Template 4: Claim Approved
- **ID:** `succession_approved`
- **Variables:** `{{nominee_name}}`, `{{user_name}}`
- **Purpose:** Sent to nominee after admin approves their document upload.

### Template 5: Succession Finalized
- **ID:** `successor_active`
- **Variables:** `{{nominee_name}}`, `{{completion_date}}`
- **Purpose:** Final audit email sent to the owner's account.

---

## 6. Code Implementation Logic
The `emailService.js` has been updated to handle these templates. Below is the internal logic for the payload structure:

```javascript
// Generic Payload Structure for Template API
{
  "template_id": "MSG91_TEMPLATE_ID",
  "recipients": [
    {
      "to": [{ "email": "recipient@example.com" }],
      "variables": {
        "user_name": "John Doe",
        "otp": "123456"
      }
    }
  ],
  "from": {
    "name": "Stardust Vault",
    "email": "vault@stardustlab.xyz"
  },
  "domain": "stardustlab.xyz"
}
```

---

## 7. Migration Checklist
1. [ ] Verified SPF/DKIM records for `stardustlab.xyz` in DNS.
2. [ ] Connected domain to "Email" service in MSG91 dashboard.
3. [ ] All 5 templates created and "Approved" in MSG91.
4. [ ] Production `.env` updated with new IDs.
5. [ ] Verified `sendEmailOTP` function by logging in.
6. [ ] **Final Step:** Delete legacy SES credentials from AWS IAM to prevent accidental billing.

## 8. Troubleshooting
- **Error 422:** Usually means the `domain` in the payload doesn't match the verified domain in MSG91, or the domain isn't "Connected" to the Email service.
- **Variables not showing:** Ensure variables are correctly mapped in the `recipients[0].variables` object in the API call.

---
*End of Document*
