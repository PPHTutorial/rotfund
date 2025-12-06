import { Request, Response, NextFunction } from 'express';
import { AuthRequest } from '../middleware/authenticate';
import { AppError } from '../middleware/errorHandler';
import { logger } from '../utils/logger';
import { getAuth, getFirestore } from '../config/firebase.config';
import { generateToken } from '../utils/jwt.utils';

export const authController = {
  register: async (req: Request, res: Response, next: NextFunction) => {
    try {
      const { email, password, fullName, phoneNumber, locationData } = req.body;

      // Check if user already exists by email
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

      // Check if phone number already exists
      const firestore = getFirestore();
      if (phoneNumber) {
        const phoneQuery = await firestore
          .collection('users')
          .where('phoneNumber', '==', phoneNumber)
          .limit(1)
          .get();

        if (!phoneQuery.empty) {
          throw new Error('Phone number is already registered');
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

      // Create user document in Firestore (firestore already declared above)
      const userData: any = {
        uid: userRecord.uid,
        email,
        fullName,
        phoneNumber,
        createdAt: new Date(),
        updatedAt: new Date(),
        kycStatus: 'pending',
        isActive: true,
      };

      // Add location data if provided (excluding asn, company, threat)
      if (locationData) {
        if (locationData.ip) userData.ipAddress = locationData.ip;
        if (locationData.is_eu !== undefined) userData.isEu = locationData.is_eu;
        if (locationData.city) userData.city = locationData.city;
        if (locationData.region) userData.region = locationData.region;
        if (locationData.region_code) userData.regionCode = locationData.region_code;
        if (locationData.region_type) userData.regionType = locationData.region_type;
        if (locationData.country_name) userData.countryName = locationData.country_name;
        if (locationData.country_code) userData.countryCode = locationData.country_code;
        if (locationData.continent_name) userData.continentName = locationData.continent_name;
        if (locationData.continent_code) userData.continentCode = locationData.continent_code;
        if (locationData.latitude !== undefined) userData.latitude = locationData.latitude;
        if (locationData.longitude !== undefined) userData.longitude = locationData.longitude;
        if (locationData.postal) userData.postal = locationData.postal;
        if (locationData.calling_code) userData.callingCode = locationData.calling_code;
        if (locationData.flag) userData.flag = locationData.flag;
        if (locationData.emoji_flag) userData.emojiFlag = locationData.emoji_flag;
        if (locationData.emoji_unicode) userData.emojiUnicode = locationData.emoji_unicode;
        if (locationData.languages) userData.languages = locationData.languages;
        if (locationData.currency) userData.currency = locationData.currency;
        if (locationData.time_zone) userData.timeZone = locationData.time_zone;
        if (locationData.accuracy_radius !== undefined) userData.accuracyRadius = locationData.accuracy_radius;
        
        // Add residence data (detailed address from reverse geocoding)
        if (locationData.residence) {
          userData.residence = {
            formattedAddress: locationData.residence.formatted_address,
            houseNumber: locationData.residence.house_number,
            road: locationData.residence.road,
            neighbourhood: locationData.residence.neighbourhood,
            town: locationData.residence.town || locationData.residence.village,
            county: locationData.residence.county,
            state: locationData.residence.state,
            stateDistrict: locationData.residence.state_district,
            postcode: locationData.residence.postcode,
            country: locationData.residence.country,
            countryCode: locationData.residence.country_code,
          };
        }
      }

      await firestore.collection('users').doc(userRecord.uid).set(userData);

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

  checkPhoneAvailability: async (
    req: Request,
    res: Response,
    next: NextFunction,
  ) => {
    try {
      const { phoneNumber } = req.body;

      if (!phoneNumber) {
        return res.status(400).json({
          success: false,
          error: 'Phone number is required',
        });
      }

      const firestore = getFirestore();
      const phoneQuery = await firestore
        .collection('users')
        .where('phoneNumber', '==', phoneNumber)
        .limit(1)
        .get();

      const isAvailable = phoneQuery.empty;

      res.status(200).json({
        success: true,
        available: isAvailable,
        message: isAvailable
          ? 'Phone number is available'
          : 'Phone number is already registered',
      });
    } catch (error: any) {
      logger.error('Error checking phone availability:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 500;
      appError.isOperational = true;
      next(appError);
    }
  },

  googleSignIn: async (req: Request, res: Response, next: NextFunction) => {
    try {
    } catch (error: any) {
      logger.error('Error in Google sign-in:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 500;
      appError.isOperational = true;
      next(appError);
    }
  },
};
 