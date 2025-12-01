import { Response, NextFunction } from 'express';
import { AuthRequest } from '../middleware/authenticate';
import { logger } from '../utils/logger';
import { getFirestore } from '../config/firebase.config';
import { AppError } from '../middleware/errorHandler';

export const kycController = {
  submitKYC: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      if (!req.user) {
        throw new Error('User not authenticated');
      }

      const { selfieUrl, idFrontUrl, idBackUrl, documentType, documentNumber } =
        req.body;

      if (!selfieUrl || !idFrontUrl || !documentType || !documentNumber) {
        throw new Error('Missing required KYC information');
      }

      const firestore = getFirestore();
      const kycData = {
        userId: req.user.uid,
        selfieUrl,
        idFrontUrl,
        idBackUrl: idBackUrl || null,
        documentType,
        documentNumber,
        status: 'pending',
        submittedAt: new Date(),
        updatedAt: new Date(),
      };

      // Save KYC submission
      await firestore
        .collection('kyc_verifications')
        .doc(req.user.uid)
        .set(kycData, { merge: true });

      // Update user KYC status
      await firestore.collection('users').doc(req.user.uid).update({
        kycStatus: 'pending',
        kycSubmittedAt: new Date(),
        updatedAt: new Date(),
      });

      logger.info('KYC submitted successfully', {
        userId: req.user.uid,
        documentType,
      });

      res.status(201).json({
        success: true,
        message: 'KYC submitted successfully',
        data: {
          kyc: kycData,
        },
      });
    } catch (error: any) {
      logger.error('Error submitting KYC:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 400;
      appError.isOperational = true;
      next(appError);
    }
  },

  getKYCStatus: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      if (!req.user) {
        throw new Error('User not authenticated');
      }

      const firestore = getFirestore();
      const kycDoc = await firestore
        .collection('kyc_verifications')
        .doc(req.user.uid)
        .get();

      if (!kycDoc.exists) {
        res.status(200).json({
          success: true,
          data: {
            status: 'not_submitted',
            message: 'KYC not yet submitted',
          },
        });
        return;
      }

      const kycData = kycDoc.data();

      logger.info('KYC status retrieved', {
        userId: req.user.uid,
        status: kycData?.status,
      });

      res.status(200).json({
        success: true,
        data: {
          kyc: {
            id: kycDoc.id,
            ...kycData,
          },
        },
      });
    } catch (error: any) {
      logger.error('Error getting KYC status:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 500;
      appError.isOperational = true;
      next(appError);
    }
  },
};
