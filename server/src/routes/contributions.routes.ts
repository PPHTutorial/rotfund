import { Router } from 'express';
import { authenticate } from '../middleware/authenticate';
import { transactionRateLimiter } from '../middleware/rateLimiter';
import { validateRequest } from '../middleware/validateRequest';
import { payContributionSchema } from '../schemas/contribution.schema';
import { contributionController } from '../controllers/contribution.controller';

export const contributionRoutes = Router();

// All contribution routes require authentication
contributionRoutes.use(authenticate);

contributionRoutes.get('/', contributionController.getContributions);
contributionRoutes.post(
  '/pay',
  transactionRateLimiter,
  validateRequest(payContributionSchema),
  contributionController.payContribution,
);
contributionRoutes.get('/:id', contributionController.getContributionById);

