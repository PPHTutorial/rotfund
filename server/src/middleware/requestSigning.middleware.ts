import { Request, Response, NextFunction } from 'express';
import { logger } from '../utils/logger';
import { verifyRequest } from '../utils/requestSigner';

/**
 * Request Signing Middleware
 * Verifies request signatures for sensitive operations
 */
export const requireRequestSignature = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  // Only require signing for state-changing operations
  if (['GET', 'HEAD', 'OPTIONS'].includes(req.method)) {
    return next();
  }

  const signature = req.headers['x-request-signature'] as string;
  const timestamp = parseInt(req.headers['x-request-timestamp'] as string);

  if (!signature || !timestamp) {
    logger.warn('Missing request signature or timestamp', {
      path: req.path,
      hasSignature: !!signature,
      hasTimestamp: !!timestamp,
    });

    return res.status(400).json({
      success: false,
      message: 'Request signature required',
    });
  }

  // Verify signature
  const isValid = verifyRequest(req.body, timestamp, signature);

  if (!isValid) {
    logger.warn('Invalid request signature', {
      path: req.path,
      ip: req.ip,
    });

    return res.status(403).json({
      success: false,
      message: 'Invalid request signature',
    });
  }

  next();
};

