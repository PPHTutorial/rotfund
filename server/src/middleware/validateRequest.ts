import { Request, Response, NextFunction } from 'express';
import { ZodSchema } from 'zod';
import { AppError } from './errorHandler';

export const validateRequest = (schema: ZodSchema) => {
  return (req: Request, res: Response, next: NextFunction) => {
    try {
      schema.parse({
        body: req.body,
        query: req.query,
        params: req.params,
      });
      next();
    } catch (error: any) {
      const err: AppError = new Error('Validation failed');
      err.statusCode = 400;
      err.isOperational = true;
      err.message = error.errors?.[0]?.message || 'Invalid request data';
      next(err);
    }
  };
};

