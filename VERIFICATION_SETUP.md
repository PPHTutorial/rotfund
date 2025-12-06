# Verification Setup Guide

This guide covers setting up email and phone verification for the Rotfund application.

## 📋 Table of Contents

1. [Environment Variables](#environment-variables)
2. [Email Configuration](#email-configuration)
3. [SMS Configuration](#sms-configuration)
4. [Verification Flow](#verification-flow)
5. [Testing](#testing)

## 🔐 Environment Variables

Add the following variables to `server/.env`:

### Email Configuration (SMTP)

```env
# SMTP Configuration for Email Verification
SMTP_HOST=smtp.gmail.com
SMTP_PORT=465
SMTP_USER=your-email@gmail.com
SMTP_PASS=your-app-password
```

**Note:** For Gmail, you need to:
1. Enable 2-Step Verification
2. Generate an App Password (not your regular password)
3. Use the App Password in `SMTP_PASS`

### SMS Configuration (Nalo Solutions)

```env
# Nalo Solutions SMS API Configuration
NALO_API_KEY=your-nalo-api-key
NALO_SENDER_ID=Rotfund
```

**Note:** 
- Get your API key from [Nalo Solutions](https://nalosolutions.com)
- `NALO_SENDER_ID` is the name that appears as the sender (max 11 characters)

## 📧 Email Configuration

### Gmail Setup

1. Go to your Google Account settings
2. Enable 2-Step Verification
3. Go to App Passwords
4. Generate a new app password for "Mail"
5. Use this password in `SMTP_PASS`

### Other SMTP Providers

**Outlook/Hotmail:**
```env
SMTP_HOST=smtp-mail.outlook.com
SMTP_PORT=587
SMTP_USER=your-email@outlook.com
SMTP_PASS=your-password
```

**Custom SMTP:**
```env
SMTP_HOST=your-smtp-server.com
SMTP_PORT=465  # or 587 for TLS
SMTP_USER=your-username
SMTP_PASS=your-password
```

## 📱 SMS Configuration

### Nalo Solutions Setup

1. Sign up at [Nalo Solutions](https://nalosolutions.com)
2. Get your API key from the dashboard
3. Add funds to your account
4. Configure sender ID (must be approved)

### Alternative SMS Providers

If you want to use a different SMS provider, update `server/src/services/sms.service.ts`:

**Twilio:**
```typescript
import twilio from 'twilio';

const client = twilio(
  process.env.TWILIO_ACCOUNT_SID,
  process.env.TWILIO_AUTH_TOKEN
);

export async function sendSMS(phoneNumber: string, message: string) {
  await client.messages.create({
    body: message,
    from: process.env.TWILIO_PHONE_NUMBER,
    to: phoneNumber,
  });
}
```

**Environment variables for Twilio:**
```env
TWILIO_ACCOUNT_SID=your-account-sid
TWILIO_AUTH_TOKEN=your-auth-token
TWILIO_PHONE_NUMBER=+1234567890
```

## 🔄 Verification Flow

### User Registration Flow

1. User registers with email and phone
2. User is redirected to `/verification` page
3. User receives verification codes via email and SMS
4. User enters codes to verify
5. Once both verified, user can access the app

### API Endpoints

#### Email Verification

**Send Code:**
```
POST /api/verification/email/send
Headers: Authorization: Bearer <token>
Body: { "email": "user@example.com" }
```

**Verify Code:**
```
POST /api/verification/email/verify
Headers: Authorization: Bearer <token>
Body: { "email": "user@example.com", "code": "123456" }
```

#### Phone Verification

**Send Code:**
```
POST /api/verification/phone/send
Headers: Authorization: Bearer <token>
Body: { "phoneNumber": "+233240841448" }
```

**Verify Code:**
```
POST /api/verification/phone/verify
Headers: Authorization: Bearer <token>
Body: { "phoneNumber": "+233240841448", "code": "123456" }
```

## 🧪 Testing

### Test Email Verification

1. Register a new account
2. Check your email for the verification code
3. Enter the code in the verification page
4. Verify success message appears

### Test Phone Verification

1. Register with a valid phone number
2. Check your phone for the SMS code
3. Enter the code in the verification page
4. Verify success message appears

### Test Google Sign-In

1. Click "Sign In with Google" on welcome page
2. Select your Google account
3. Should navigate to home page on success
4. Check for any error messages

## 🔧 Troubleshooting

### Email Not Sending

1. **Check SMTP credentials:**
   - Verify `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS` are correct
   - For Gmail, ensure you're using an App Password, not your regular password

2. **Check server logs:**
   ```bash
   # Look for email transporter verification
   ✅ Email transporter is ready
   ```

3. **Test SMTP connection:**
   ```typescript
   // In server/src/services/email.service.ts
   await verifyEmailTransporter();
   ```

### SMS Not Sending

1. **Check Nalo API key:**
   - Verify `NALO_API_KEY` is correct
   - Check your Nalo account balance

2. **Check phone number format:**
   - Must be in E.164 format: `+233240841448`
   - No spaces or special characters

3. **Check server logs:**
   ```bash
   # Look for SMS sending logs
   Sending SMS to: +233240841448
   ✅ SMS sent successfully
   ```

### Google Sign-In Not Working

1. **Check Firebase configuration:**
   - Verify `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) are configured
   - Ensure Google Sign-In is enabled in Firebase Console

2. **Check OAuth consent screen:**
   - Go to Google Cloud Console
   - Configure OAuth consent screen
   - Add your app's package name and SHA-1 fingerprint

3. **Check error messages:**
   - Look for specific Firebase error codes
   - Common issues: `DEVELOPER_ERROR`, `NETWORK_ERROR`, `SIGN_IN_CANCELLED`

## 📚 Additional Resources

- [Nodemailer Documentation](https://nodemailer.com/)
- [Nalo Solutions API](https://nalosolutions.com/api-docs)
- [Firebase Auth Google Sign-In](https://firebase.google.com/docs/auth/web/google-signin)
- [Gmail App Passwords](https://support.google.com/accounts/answer/185833)

---

**Last Updated:** 2025-12-02
**Maintained by:** Rotfund Development Team

