import { Request, Response, NextFunction } from 'express';
import { logger } from '../utils/logger';
import { getFirebaseAdmin } from '../config/firebase.config';
import { decodeToken } from '../utils/jwt.utils';

/**
 * Token Blacklist Middleware
 * Checks if token has been revoked/blacklisted
 */
export const checkTokenBlacklist = async (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return next();
    }

    const token = authHeader.substring(7);
    const decoded = decodeToken(token);

    if (!decoded || !decoded.uid) {
      return next();
    }

    // Check blacklist in Firestore
    const admin = getFirebaseAdmin();
    const blacklistDoc = await admin
      .firestore()
      .collection('token_blacklist')
      .doc(decoded.uid)
      .get();

    if (blacklistDoc.exists) {
      const blacklistData = blacklistDoc.data();
      const blacklistedTokens = blacklistData?.tokens || [];

      // Check if this specific token is blacklisted
      const tokenHash = hashToken(token);
      if (blacklistedTokens.includes(tokenHash)) {
        logger.warn('Blacklisted token used', {
          uid: decoded.uid,
          path: req.path,
        });

        return res.status(401).json({
          success: false,
          message: 'Token has been revoked',
        });
      }
    }

    next();
  } catch (error) {
    logger.error('Error checking token blacklist:', error);
    next(); // Allow request to proceed on error
  }
};

/**
 * Hash token for storage
 */
function hashToken(token: string): string {
  const crypto = require('crypto');
  return crypto.createHash('sha256').update(token).digest('hex');
}

/**
 * Add token to blacklist
 */
export const blacklistToken = async (userId: string, token: string) => {
  try {
    const admin = getFirebaseAdmin();
    const tokenHash = hashToken(token);

    await admin
      .firestore()
      .collection('token_blacklist')
      .doc(userId)
      .set(
        {
          tokens: admin.firestore.FieldValue.arrayUnion(tokenHash),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );

    logger.info('Token blacklisted', { userId });
  } catch (error) {
    logger.error('Error blacklisting token:', error);
    throw error;
  }
};

