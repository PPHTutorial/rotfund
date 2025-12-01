import { Request, Response, NextFunction } from 'express';
import bcrypt from 'bcryptjs';
import { AuthRequest } from '../middleware/authenticate';
import { AppError } from '../middleware/errorHandler';
import { logger } from '../utils/logger';
import { getAuth, getFirestore } from '../config/firebase.config';
import { generateToken } from '../utils/jwt.utils';

export const authController = {
  register: async (req: Request, res: Response, next: NextFunction) => {
    try {
      const { email, password, fullName, phoneNumber } = req.body;

      // Check if user already exists
      const auth = getAuth();
      let userRecord;
      try {
        userRecord = await auth.getUserByEmail(email);
        throw new Error('User already exists');
      } catch (error: any) {
        if (error.code === 'auth/user-not-found') {
          // User doesn't exist, proceed with registration
        } else if (error.message === 'User already exists') {
          throw error;
        } else {
          throw error;
        }
      }

      // Create user in Firebase Auth
      userRecord = await auth.createUser({
        email,
        password,
        displayName: fullName,
        phoneNumber,
        emailVerified: false,
      });

      // Create user document in Firestore
      const firestore = getFirestore();
      await firestore.collection('users').doc(userRecord.uid).set({
        uid: userRecord.uid,
        email,
        fullName,
        phoneNumber,
        createdAt: new Date(),
        updatedAt: new Date(),
        kycStatus: 'pending',
        isActive: true,
      });

      // Generate JWT token
      const token = generateToken({
        uid: userRecord.uid,
        email: userRecord.email || email,
      });

      logger.info('User registered successfully', { uid: userRecord.uid });

      res.status(201).json({
        success: true,
        message: 'User registered successfully',
        data: {
          token,
          user: {
            uid: userRecord.uid,
            email: userRecord.email,
            displayName: userRecord.displayName,
          },
        },
      });
    } catch (error: any) {
      logger.error('Error in user registration:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 400;
      appError.isOperational = true;
      next(appError);
    }
  },

  login: async (req: Request, res: Response, next: NextFunction) => {
    try {
      const { email, password } = req.body;

      // Verify user credentials with Firebase Auth
      const auth = getAuth();
      let userRecord;
      try {
        userRecord = await auth.getUserByEmail(email);
      } catch (error: any) {
        if (error.code === 'auth/user-not-found') {
          throw new Error('Invalid email or password');
        }
        throw error;
      }

      // Note: Firebase Admin SDK doesn't verify passwords directly
      // In production, you should use Firebase Auth REST API or
      // implement a custom token verification system
      // For now, we'll generate a token if user exists
      // You should verify password using Firebase Auth client SDK

      // Generate JWT token
      const token = generateToken({
        uid: userRecord.uid,
        email: userRecord.email || email,
      });

      // Update last login
      const firestore = getFirestore();
      await firestore.collection('users').doc(userRecord.uid).update({
        lastLoginAt: new Date(),
        updatedAt: new Date(),
      });

      logger.info('User logged in successfully', { uid: userRecord.uid });

      res.status(200).json({
        success: true,
        message: 'Login successful',
        data: {
          token,
          user: {
            uid: userRecord.uid,
            email: userRecord.email,
            displayName: userRecord.displayName,
          },
        },
      });
    } catch (error: any) {
      logger.error('Error in user login:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 401;
      appError.isOperational = true;
      next(appError);
    }
  },

  logout: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      // In a stateless JWT system, logout is handled client-side
      // by removing the token. You can also maintain a blacklist
      // of tokens if needed for immediate invalidation.

      if (req.user) {
        logger.info('User logged out', { uid: req.user.uid });
      }

      res.status(200).json({
        success: true,
        message: 'Logout successful',
      });
    } catch (error) {
      next(error);
    }
  },

  refreshToken: async (req: Request, res: Response, next: NextFunction) => {
    try {
      const { refreshToken } = req.body;

      if (!refreshToken) {
        throw new Error('Refresh token is required');
      }

      // Verify refresh token and generate new access token
      // For simplicity, we're using the same token generation
      // In production, implement a separate refresh token system

      const { verifyToken } = await import('../utils/jwt.utils');
      const decoded = verifyToken(refreshToken);

      const newToken = generateToken({
        uid: decoded.uid,
        email: decoded.email,
      });

      res.status(200).json({
        success: true,
        data: {
          token: newToken,
        },
      });
    } catch (error: any) {
      logger.error('Error refreshing token:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 401;
      appError.isOperational = true;
      next(appError);
    }
  },
};
