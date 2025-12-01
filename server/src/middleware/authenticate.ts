import { Request, Response, NextFunction } from 'express';
import { AppError } from './errorHandler';
import { verifyToken } from '../utils/jwt.utils';

export interface AuthRequest extends Request {
  user?: {
    uid: string;
    email: string;
  };
}

export const authenticate = (
  req: AuthRequest,
  _res: Response,
  next: NextFunction,
) => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      const err: AppError = new Error('No token provided') as AppError;
      err.statusCode = 401;
      err.isOperational = true;
      return next(err);
    }

    const token = authHeader.substring(7);
    const decoded = verifyToken(token);

    req.user = {
      uid: decoded.uid,
      email: decoded.email,
    };

    next();
  } catch (error) {
    const err: AppError = error as AppError;
    err.statusCode = 401;
    err.isOperational = true;
    err.message = err.message || 'Invalid or expired token';
    next(err);
  }
};

