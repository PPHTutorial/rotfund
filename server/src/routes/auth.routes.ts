import { Router } from 'express';
import { authRateLimiter } from '../middleware/rateLimiter';
import { validateRequest } from '../middleware/validateRequest';
import { loginSchema, registerSchema } from '../schemas/auth.schema';
import { authController } from '../controllers/auth.controller';

export const authRoutes = Router();

authRoutes.post(
  '/register',
  authRateLimiter,
  validateRequest(registerSchema),
  authController.register,
);

authRoutes.post(
  '/login',
  authRateLimiter,
  validateRequest(loginSchema),
  authController.login,
);

authRoutes.post('/logout', authController.logout);
authRoutes.post('/refresh-token', authController.refreshToken);

