import { Request, Response, NextFunction } from 'express';
import { AuthRequest } from './authenticate';
import { getFirebaseAdmin } from '../config/firebase.config';
import { logger } from '../utils/logger';
import { AppError } from './errorHandler';

/**
 * Middleware to check if user is an admin
 * Verifies user has admin role in Firestore
 */
export const requireAdmin = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction,
) => {
  try {
    if (!req.user) {
      return res.status(401).json({ success: false, message: 'Authentication required' });
    }

    const admin = getFirebaseAdmin();
    const userDoc = await admin.firestore().collection('users').doc(req.user.uid).get();

    if (!userDoc.exists) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    const userData = userDoc.data();
    const isAdmin = userData?.role === 'admin' || userData?.isAdmin === true;

    if (!isAdmin) {
      logger.warn(`Unauthorized admin access attempt by user: ${req.user.uid}`);
      return res.status(403).json({ success: false, message: 'Admin access required' });
    }

    next();
  } catch (error) {
    logger.error('Error checking admin status:', error);
    next(new AppError('Failed to verify admin status', 500));
  }
};

