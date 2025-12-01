import { Request, Response, NextFunction } from 'express';
import { logger } from '../utils/logger';
import crypto from 'crypto';

/**
 * CSRF Protection Middleware
 * Generates and validates CSRF tokens for state-changing operations
 */
export const csrfProtection = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  // Skip CSRF for GET, HEAD, OPTIONS
  if (['GET', 'HEAD', 'OPTIONS'].includes(req.method)) {
    return next();
  }

  // Generate token if not exists
  if (!req.session?.csrfToken) {
    req.session = req.session || {};
    req.session.csrfToken = crypto.randomBytes(32).toString('hex');
  }

  // For state-changing operations, require CSRF token
  const token = req.headers['x-csrf-token'] as string;
  const sessionToken = req.session.csrfToken;

  if (!token || token !== sessionToken) {
    logger.warn('CSRF token validation failed', {
      path: req.path,
      ip: req.ip,
      hasToken: !!token,
    });

    return res.status(403).json({
      success: false,
      message: 'Invalid CSRF token',
    });
  }

  next();
};

/**
 * Get CSRF token (for client)
 */
export const getCsrfToken = (req: Request): string => {
  if (!req.session?.csrfToken) {
    req.session = req.session || {};
    req.session.csrfToken = crypto.randomBytes(32).toString('hex');
  }
  return req.session.csrfToken;
};

