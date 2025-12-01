import crypto from 'crypto';
import { logger } from './logger';

/**
 * Request Signing Utility
 * Signs requests to prevent tampering
 */
const SIGNING_SECRET = process.env.REQUEST_SIGNING_SECRET || '';

/**
 * Sign request data
 */
export const signRequest = (data: any, timestamp: number): string => {
  if (!SIGNING_SECRET) {
    logger.warn('Request signing secret not configured');
    return '';
  }

  const payload = JSON.stringify(data) + timestamp;
  return crypto
    .createHmac('sha256', SIGNING_SECRET)
    .update(payload)
    .digest('hex');
};

/**
 * Verify request signature
 */
export const verifyRequest = (
  data: any,
  timestamp: number,
  signature: string,
  maxAge: number = 300000, // 5 minutes
): boolean => {
  if (!SIGNING_SECRET) {
    return true; // Skip verification if not configured
  }

  // Check timestamp freshness
  const now = Date.now();
  if (Math.abs(now - timestamp) > maxAge) {
    logger.warn('Request timestamp too old or in future', {
      timestamp,
      now,
      diff: Math.abs(now - timestamp),
    });
    return false;
  }

  // Verify signature
  const expectedSignature = signRequest(data, timestamp);
  const isValid = crypto.timingSafeEqual(
    Buffer.from(signature),
    Buffer.from(expectedSignature),
  );

  if (!isValid) {
    logger.warn('Request signature verification failed', {
      expected: expectedSignature.substring(0, 8),
      received: signature.substring(0, 8),
    });
  }

  return isValid;
};

