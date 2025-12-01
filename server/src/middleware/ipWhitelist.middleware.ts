import { Request, Response, NextFunction } from 'express';
import { logger } from '../utils/logger';

/**
 * IP Whitelist Middleware for Admin Routes
 * Restricts admin endpoints to specific IP addresses
 */
export const adminIPWhitelist = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  const allowedIPs = process.env.ADMIN_ALLOWED_IPS?.split(',') || [];
  const clientIP =
    (req.headers['x-forwarded-for'] as string)?.split(',')[0]?.trim() ||
    req.ip ||
    req.socket.remoteAddress;

  // If no IPs configured, allow all (development mode)
  if (allowedIPs.length === 0) {
    if (process.env.NODE_ENV === 'production') {
      logger.warn('Admin IP whitelist not configured in production');
      return res.status(403).json({
        success: false,
        message: 'Admin access restricted',
      });
    }
    return next();
  }

  // Check if IP is whitelisted
  const isAllowed = allowedIPs.some((ip) => {
    // Support CIDR notation
    if (ip.includes('/')) {
      return isIPInCIDR(clientIP, ip);
    }
    return clientIP === ip || clientIP?.startsWith(ip);
  });

  if (!isAllowed) {
    logger.warn('Admin access denied from non-whitelisted IP', {
      ip: clientIP,
      path: req.path,
    });

    return res.status(403).json({
      success: false,
      message: 'Access denied from this IP address',
    });
  }

  next();
};

/**
 * Check if IP is in CIDR range
 */
function isIPInCIDR(ip: string, cidr: string): boolean {
  try {
    const [network, prefixLength] = cidr.split('/');
    const mask = ~(2 ** (32 - parseInt(prefixLength)) - 1);
    const ipNum = ipToNumber(ip);
    const networkNum = ipToNumber(network);
    return (ipNum & mask) === (networkNum & mask);
  } catch {
    return false;
  }
}

/**
 * Convert IP to number
 */
function ipToNumber(ip: string): number {
  return ip
    .split('.')
    .reduce((acc, octet) => (acc << 8) + parseInt(octet, 10), 0) >>> 0;
}

