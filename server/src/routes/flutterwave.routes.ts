import { Router } from 'express';
import { authenticate } from '../middleware/authenticate';
import { transactionRateLimiter } from '../middleware/rateLimiter';
import { validateRequest } from '../middleware/validateRequest';
import { verifyPaymentSchema } from '../schemas/flutterwave.schema';
import { flutterwaveController } from '../controllers/flutterwave.controller';

export const flutterwaveRoutes = Router();

// Verify payment requires authentication
flutterwaveRoutes.post(
  '/verify',
  authenticate,
  transactionRateLimiter,
  validateRequest(verifyPaymentSchema),
  flutterwaveController.verifyPayment,
);

// Webhook doesn't require authentication (uses signature verification instead)
flutterwaveRoutes.post('/webhook', flutterwaveController.handleWebhook);

