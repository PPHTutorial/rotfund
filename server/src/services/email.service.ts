import nodemailer from 'nodemailer';
import { logger } from '../utils/logger';

export interface EmailOptions {
  subject: string;
  html: string;
  text: string;
}

// Create transporter using SMTP credentials
const transporter = nodemailer.createTransport({
  host: process.env.SMTP_HOST,
  port: parseInt(process.env.SMTP_PORT || '465'),
  secure: true, // true for 465, false for other ports
  auth: {
    user: process.env.SMTP_USER,
    pass: process.env.SMTP_PASS,
  },
});

// Verify transporter configuration on startup
export async function verifyEmailTransporter() {
  try {
    await transporter.verify();
    logger.info('✅ Email transporter is ready');
    return true;
  } catch (error) {
    logger.error('❌ Email transporter verification failed:', error);
    return false;
  }
}

// Send email function
export async function sendEmail(
  to: string,
  options: EmailOptions,
): Promise<{ success: boolean; messageId?: string; error?: string }> {
  try {
    const info = await transporter.sendMail({
      from: `Rotfund <${process.env.SMTP_USER}>`,
      to,
      subject: options.subject,
      text: options.text,
      html: options.html,
    });

    logger.info('✅ Email sent successfully:', info.messageId);
    return { success: true, messageId: info.messageId };
  } catch (error) {
    logger.error('❌ Email sending failed:', error);
    return {
      success: false,
      error: error instanceof Error ? error.message : 'Unknown error',
    };
  }
}


