import { Request, Response, NextFunction } from 'express';
import { logger } from '../utils/logger';

/**
 * Security middleware to add additional security headers and checks
 */
export const securityMiddleware = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  // Add security headers
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('X-XSS-Protection', '1; mode=block');
  res.setHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
  res.setHeader('Permissions-Policy', 'geolocation=(), microphone=(), camera=()');

  // Remove sensitive headers
  res.removeHeader('X-Powered-By');

  // Log security events
  if (req.headers['x-forwarded-for']) {
    logger.info('Request from proxy', {
      ip: req.headers['x-forwarded-for'],
      path: req.path,
    });
  }

  // Check for suspicious patterns
  const suspiciousPatterns = [
    /\.\./, // Path traversal
    /<script/i, // XSS attempts
    /union.*select/i, // SQL injection
    /eval\(/i, // Code injection
  ];

  const requestString = JSON.stringify({
    path: req.path,
    query: req.query,
    body: typeof req.body === 'string' ? req.body : JSON.stringify(req.body),
  });

  for (const pattern of suspiciousPatterns) {
    if (pattern.test(requestString)) {
      logger.warn('Suspicious request detected', {
        pattern: pattern.toString(),
        path: req.path,
        ip: req.ip,
      });
      return res.status(400).json({
        success: false,
        message: 'Invalid request',
      });
    }
  }

  next();
};

/**
 * Request size limiter
 */
export const requestSizeLimiter = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  const maxSize = 10 * 1024 * 1024; // 10MB
  const contentLength = req.headers['content-length'];

  if (contentLength && parseInt(contentLength) > maxSize) {
    logger.warn('Request too large', {
      size: contentLength,
      path: req.path,
    });
    return res.status(413).json({
      success: false,
      message: 'Request entity too large',
    });
  }

  next();
};

