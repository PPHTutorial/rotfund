import { Router } from 'express';
import { authenticate } from '../middleware/authenticate';
import { transactionRateLimiter } from '../middleware/rateLimiter';
import { validateRequest } from '../middleware/validateRequest';
import { processPayoutSchema } from '../schemas/payout.schema';
import { payoutController } from '../controllers/payout.controller';

export const payoutRoutes = Router();

// All payout routes require authentication
payoutRoutes.use(authenticate);

payoutRoutes.get('/', payoutController.getPayouts);
payoutRoutes.post(
  '/process',
  transactionRateLimiter,
  validateRequest(processPayoutSchema),
  payoutController.processPayout,
);
payoutRoutes.get('/:id', payoutController.getPayoutById);

