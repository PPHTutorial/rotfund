import { Router } from 'express';
import { verificationController } from '../controllers/verification.controller';
import { authenticate } from '../middleware/authenticate';
import { authRateLimiter } from '../middleware/rateLimiter';

export const verificationRoutes = Router();

// Email verification routes
verificationRoutes.post(
  '/email/send',
  authenticate,
  authRateLimiter,
  verificationController.sendEmailVerification,
);

verificationRoutes.post(
  '/email/verify',
  authenticate,
  authRateLimiter,
  verificationController.verifyEmail,
);

// Phone verification routes
verificationRoutes.post(
  '/phone/send',
  authenticate,
  authRateLimiter,
  verificationController.sendPhoneVerification,
);

verificationRoutes.post(
  '/phone/verify',
  authenticate,
  authRateLimiter,
  verificationController.verifyPhone,
);

