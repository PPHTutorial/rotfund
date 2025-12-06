import { Router } from 'express';
import { authController } from '../controllers/auth.controller';
import { validateRequest } from '../middleware/validateRequest';
import { registerSchema, loginSchema } from '../schemas/auth.schema';
import { authRateLimiter } from '../middleware/rateLimiter';

export const authRoutes = Router();

// Register route
authRoutes.post(
  '/register',
  authRateLimiter,
  validateRequest(registerSchema),
  authController.register,
);

// Login route
authRoutes.post(
  '/login',
  authRateLimiter,
  validateRequest(loginSchema),
  authController.login,
);

// Google sign-in route
authRoutes.post('/google', authRateLimiter, authController.googleSignIn);

// Logout route (requires authentication)
authRoutes.post('/logout', authController.logout);

// Check phone number availability
authRoutes.post('/check-phone', authRateLimiter, authController.checkPhoneAvailability);
