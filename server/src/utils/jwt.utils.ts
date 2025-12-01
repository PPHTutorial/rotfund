import jwt from 'jsonwebtoken';
import { logger } from './logger';
import dotenv from 'dotenv';

dotenv.config();

const JWT_SECRET = process.env.JWT_SECRET;
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN;

if (!JWT_SECRET || JWT_SECRET.length < 32) {
  throw new Error(
    'JWT_SECRET must be set and at least 32 characters long. This is a critical security requirement.',
  );
}

export interface JWTPayload {
  uid: string;
  email: string;
  iat?: number;
  exp?: number;
}

export const generateToken = (payload: { uid: string; email: string }): string => {
  try {
    return jwt.sign(payload, JWT_SECRET, {
      expiresIn: JWT_EXPIRES_IN,
      issuer: 'rotfund-backend',
      audience: 'rotfund-app',
    } as jwt.SignOptions);
  } catch (error) {
    logger.error('Error generating JWT token:', error);
    throw new Error('Failed to generate token');
  }
};

export const verifyToken = (token: string): JWTPayload => {
  try {
    const decoded = jwt.verify(token, JWT_SECRET, {
      issuer: 'rotfund-backend',
      audience: 'rotfund-app',
    }) as JWTPayload;
    return decoded;
  } catch (error) {
    logger.error('Error verifying JWT token:', error);
    throw new Error('Invalid or expired token');
  }
};

export const decodeToken = (token: string): JWTPayload | null => {
  try {
    return jwt.decode(token) as JWTPayload;
  } catch (error) {
    logger.error('Error decoding JWT token:', error);
    return null;
  }
};

