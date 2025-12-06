import { Request, Response, NextFunction } from 'express';
import { AuthRequest } from '../middleware/authenticate';
import { AppError } from '../middleware/errorHandler';
import { logger } from '../utils/logger';
import { getFirestore } from '../config/firebase.config';
import { sendEmail } from '../services/email.service';
import { sendSMS } from '../services/sms.service';
import { generateVerificationCode } from '../utils/verification.utils';

export const verificationController = {
  // Send email verification code
  sendEmailVerification: async (
    req: AuthRequest,
    res: Response,
    next: NextFunction,
  ) => {
    try {
      if (!req.user) {
        throw new Error('User not authenticated');
      }

      const { email } = req.body;
      const userId = req.user.uid;

      if (!email) {
        return res.status(400).json({
          success: false,
          error: 'Email is required',
        });
      }

      // Verify email belongs to user
      const firestore = getFirestore();
      const userDoc = await firestore.collection('users').doc(userId).get();
      const userData = userDoc.data();

      if (!userData || userData.email?.toLowerCase() !== email.toLowerCase()) {
        return res.status(403).json({
          success: false,
          error: 'Email does not match your account',
        });
      }

      if (userData.isEmailVerified) {
        return res.status(400).json({
          success: false,
          error: 'Email is already verified',
        });
      }

      // Generate verification code
      const code = generateVerificationCode();
      const expiresAt = new Date(Date.now() + 15 * 60 * 1000); // 15 minutes

      // Store verification code in Firestore
      await firestore.collection('email_verifications').doc(userId).set({
        userId,
        email: email.toLowerCase(),
        code,
        expiresAt,
        attempts: 0,
        createdAt: new Date(),
      });

      // Send verification email
      await sendEmail(email, {
        subject: 'Verify Your Email - Rotfund',
        html: `
          <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
            <h2>Verify Your Email Address</h2>
            <p>Your verification code is:</p>
            <h1 style="color: #011018; font-size: 32px; letter-spacing: 8px; text-align: center; margin: 20px 0;">
              ${code}
            </h1>
            <p>This code will expire in 15 minutes.</p>
            <p>If you didn't request this code, please ignore this email.</p>
          </div>
        `,
        text: `Your Rotfund verification code is: ${code}. This code will expire in 15 minutes.`,
      });

      logger.info('Email verification code sent', { userId, email });

      res.status(200).json({
        success: true,
        message: 'Verification code sent to your email',
      });
    } catch (error: any) {
      logger.error('Error sending email verification:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 500;
      appError.isOperational = true;
      next(appError);
    }
  },

  // Verify email code
  verifyEmail: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      if (!req.user) {
        throw new Error('User not authenticated');
      }

      const { email, code } = req.body;
      const userId = req.user.uid;

      if (!email || !code) {
        return res.status(400).json({
          success: false,
          error: 'Email and verification code are required',
        });
      }

      const firestore = getFirestore();
      const verificationDoc = await firestore
        .collection('email_verifications')
        .doc(userId)
        .get();

      if (!verificationDoc.exists) {
        return res.status(400).json({
          success: false,
          error: 'No verification code found. Please request a new one.',
        });
      }

      const verificationData = verificationDoc.data()!;

      // Check expiration
      if (verificationData.expiresAt.toDate() < new Date()) {
        await verificationDoc.ref.delete();
        return res.status(400).json({
          success: false,
          error: 'Verification code has expired. Please request a new one.',
        });
      }

      // Check attempts
      if (verificationData.attempts >= 5) {
        return res.status(400).json({
          success: false,
          error: 'Too many attempts. Please request a new code.',
        });
      }

      // Verify code
      if (verificationData.code !== code) {
        await verificationDoc.ref.update({
          attempts: verificationData.attempts + 1,
        });
        return res.status(400).json({
          success: false,
          error: 'Invalid verification code',
        });
      }

      // Mark email as verified
      await firestore.collection('users').doc(userId).update({
        isEmailVerified: true,
        emailVerifiedAt: new Date(),
        updatedAt: new Date(),
      });

      // Delete verification record
      await verificationDoc.ref.delete();

      logger.info('Email verified successfully', { userId, email });

      res.status(200).json({
        success: true,
        message: 'Email verified successfully',
      });
    } catch (error: any) {
      logger.error('Error verifying email:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 500;
      appError.isOperational = true;
      next(appError);
    }
  },

  // Send phone verification code
  sendPhoneVerification: async (
    req: AuthRequest,
    res: Response,
    next: NextFunction,
  ) => {
    try {
      if (!req.user) {
        throw new Error('User not authenticated');
      }

      const { phoneNumber } = req.body;
      const userId = req.user.uid;

      if (!phoneNumber) {
        return res.status(400).json({
          success: false,
          error: 'Phone number is required',
        });
      }

      // Verify phone belongs to user
      const firestore = getFirestore();
      const userDoc = await firestore.collection('users').doc(userId).get();
      const userData = userDoc.data();

      if (!userData || userData.phoneNumber !== phoneNumber) {
        return res.status(403).json({
          success: false,
          error: 'Phone number does not match your account',
        });
      }

      if (userData.isPhoneVerified) {
        return res.status(400).json({
          success: false,
          error: 'Phone number is already verified',
        });
      }

      // Generate verification code
      const code = generateVerificationCode();
      const expiresAt = new Date(Date.now() + 15 * 60 * 1000); // 15 minutes

      // Store verification code in Firestore
      await firestore.collection('phone_verifications').doc(userId).set({
        userId,
        phoneNumber,
        code,
        expiresAt,
        attempts: 0,
        createdAt: new Date(),
      });

      // Send SMS (matching Next.js project format)
      const smsMessage = `Your Rotfund verification code is: ${code}. This code will expire in 15 minutes. Do not share this code with anyone.`;
      const smsResult = await sendSMS(phoneNumber, smsMessage);
      
      if (!smsResult.success) {
        logger.error('Failed to send SMS:', smsResult.error);
        return res.status(500).json({
          success: false,
          error: smsResult.error ?? 'Failed to send verification code',
        });
      }

      logger.info('Phone verification code sent', { userId, phoneNumber });

      res.status(200).json({
        success: true,
        message: 'Verification code sent to your phone',
      });
    } catch (error: any) {
      logger.error('Error sending phone verification:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 500;
      appError.isOperational = true;
      next(appError);
    }
  },

  // Verify phone code
  verifyPhone: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      if (!req.user) {
        throw new Error('User not authenticated');
      }

      const { phoneNumber, code } = req.body;
      const userId = req.user.uid;

      if (!phoneNumber || !code) {
        return res.status(400).json({
          success: false,
          error: 'Phone number and verification code are required',
        });
      }

      const firestore = getFirestore();
      const verificationDoc = await firestore
        .collection('phone_verifications')
        .doc(userId)
        .get();

      if (!verificationDoc.exists) {
        return res.status(400).json({
          success: false,
          error: 'No verification code found. Please request a new one.',
        });
      }

      const verificationData = verificationDoc.data()!;

      // Check expiration
      if (verificationData.expiresAt.toDate() < new Date()) {
        await verificationDoc.ref.delete();
        return res.status(400).json({
          success: false,
          error: 'Verification code has expired. Please request a new one.',
        });
      }

      // Check attempts
      if (verificationData.attempts >= 5) {
        return res.status(400).json({
          success: false,
          error: 'Too many attempts. Please request a new code.',
        });
      }

      // Verify code
      if (verificationData.code !== code) {
        await verificationDoc.ref.update({
          attempts: verificationData.attempts + 1,
        });
        return res.status(400).json({
          success: false,
          error: 'Invalid verification code',
        });
      }

      // Mark phone as verified
      await firestore.collection('users').doc(userId).update({
        isPhoneVerified: true,
        phoneVerifiedAt: new Date(),
        updatedAt: new Date(),
      });

      // Delete verification record
      await verificationDoc.ref.delete();

      logger.info('Phone verified successfully', { userId, phoneNumber });

      res.status(200).json({
        success: true,
        message: 'Phone verified successfully',
      });
    } catch (error: any) {
      logger.error('Error verifying phone:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 500;
      appError.isOperational = true;
      next(appError);
    }
  },
};

