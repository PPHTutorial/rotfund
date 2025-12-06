import { Request, Response, NextFunction } from 'express';
import axios from 'axios';
import { logger } from '../utils/logger';
import { AppError } from '../middleware/errorHandler';
import { getLocationFromIP } from '../services/geolocation.service';

/**
 * Check if an IP address is private/local
 */
const isPrivateIP = (ip: string): boolean => {
  if (!ip) return true;
  
  // Remove IPv6 prefix if present
  const cleanIp = ip.replace(/^::ffff:/, '');
  
  // Check for private IP ranges
  const privateRanges = [
    /^10\./,                    // 10.0.0.0/8
    /^172\.(1[6-9]|2[0-9]|3[0-1])\./, // 172.16.0.0/12
    /^192\.168\./,             // 192.168.0.0/16
    /^127\./,                   // 127.0.0.0/8 (localhost)
    /^169\.254\./,              // 169.254.0.0/16 (link-local)
    /^::1$/,                    // IPv6 localhost
    /^fc00:/,                   // IPv6 private
    /^fe80:/,                   // IPv6 link-local
  ];
  
  return privateRanges.some(range => range.test(cleanIp));
};

/**
 * Get the client's public IP address
 * If we detect a private IP, we'll fetch the public IP from an external service
 */
const getClientPublicIP = async (req: Request): Promise<string> => {
  // Try to get IP from headers (for proxied requests)
  const forwardedFor = req.headers['x-forwarded-for'] as string;
  if (forwardedFor) {
    // X-Forwarded-For can contain multiple IPs, take the first one
    const firstIp = forwardedFor.split(',')[0].trim();
    if (firstIp && !isPrivateIP(firstIp)) {
      logger.info('Using public IP from X-Forwarded-For header', { ip: firstIp });
      return firstIp;
    }
  }

  // Try other proxy headers
  const realIp = req.headers['x-real-ip'] as string;
  if (realIp && !isPrivateIP(realIp)) {
    logger.info('Using public IP from X-Real-IP header', { ip: realIp });
    return realIp.trim();
  }

  const cfConnectingIp = req.headers['cf-connecting-ip'] as string; // Cloudflare
  if (cfConnectingIp && !isPrivateIP(cfConnectingIp)) {
    logger.info('Using public IP from CF-Connecting-IP header', { ip: cfConnectingIp });
    return cfConnectingIp.trim();
  }

  // Try Express's req.ip
  if (req.ip && !isPrivateIP(req.ip)) {
    logger.info('Using public IP from req.ip', { ip: req.ip });
    return req.ip;
  }

  // Try socket remote address
  const socketIp = req.socket.remoteAddress;
  if (socketIp && !isPrivateIP(socketIp)) {
    logger.info('Using public IP from socket', { ip: socketIp });
    return socketIp;
  }

  // If we only have private IPs, fetch public IP from external service
  const detectedIp = forwardedFor?.split(',')[0]?.trim() || realIp || req.ip || socketIp || '';
  
  if (isPrivateIP(detectedIp)) {
    logger.warn('Detected private IP, fetching public IP from external service', { detectedIp });
    try {
      // Fetch public IP from external service
      const response = await axios.get('https://api.ipify.org?format=json', { timeout: 3000 });
      if (response.data?.ip && !isPrivateIP(response.data.ip)) {
        logger.info('Fetched public IP from external service', { publicIp: response.data.ip });
        return response.data.ip;
      }
    } catch (error) {
      logger.warn('Failed to fetch public IP from external service:', error);
    }
  }

  return detectedIp;
};

export const geolocationController = {
  getLocation: async (req: Request, res: Response, next: NextFunction) => {
    try {
      // Get client's public IP address
      const clientIp = await getClientPublicIP(req);

      if (!clientIp) {
        throw new Error('Unable to determine client IP address');
      }

      // Check if GPS coordinates are provided in request body or query
      const gpsLatitude = req.body?.latitude || req.query?.latitude;
      const gpsLongitude = req.body?.longitude || req.query?.longitude;
      
      const hasGPSCoordinates = 
        gpsLatitude != null && 
        gpsLongitude != null &&
        !isNaN(Number(gpsLatitude)) &&
        !isNaN(Number(gpsLongitude));

      // Check if it's still a private IP
      const isPrivate = isPrivateIP(clientIp);
      if (isPrivate) {
        logger.warn('Client IP is private/local, geolocation may not be accurate', { ip: clientIp });
        // Still proceed, but MaxMind won't have data for private IPs
      }

      logger.info('Fetching geolocation data using MaxMind', { 
        ip: clientIp,
        isPrivate: isPrivate,
        hasGPSCoordinates: hasGPSCoordinates,
      });

      // Get location data from MaxMind (now async with reverse geocoding)
      // Pass GPS coordinates if available for high-accuracy reverse geocoding
      const locationData = await getLocationFromIP(
        clientIp,
        hasGPSCoordinates ? {
          latitude: Number(gpsLatitude),
          longitude: Number(gpsLongitude),
        } : null,
      );

      logger.info('Geolocation data retrieved successfully', {
        country: locationData.country_name,
        city: locationData.city,
        has_residence: !!locationData.residence,
      });

      res.status(200).json({
        success: true,
        data: locationData,
      });
    } catch (error: any) {
      logger.error('Error fetching geolocation data:', error);

      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 500;
      appError.isOperational = true;
      next(appError);
    }
  },
};
