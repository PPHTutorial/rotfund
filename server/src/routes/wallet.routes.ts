import { Router } from 'express';
import { authenticate } from '../middleware/authenticate';
import { transactionRateLimiter } from '../middleware/rateLimiter';
import { validateRequest } from '../middleware/validateRequest';
import { depositSchema, withdrawSchema } from '../schemas/wallet.schema';
import { walletController } from '../controllers/wallet.controller';

export const walletRoutes = Router();

// All wallet routes require authentication
walletRoutes.use(authenticate);

walletRoutes.get('/balance', walletController.getBalance);
walletRoutes.get('/transactions', walletController.getTransactions);
walletRoutes.get('/summary', walletController.getSummary);
walletRoutes.post(
  '/deposit',
  transactionRateLimiter,
  validateRequest(depositSchema),
  walletController.deposit,
);
walletRoutes.post(
  '/withdraw',
  transactionRateLimiter,
  validateRequest(withdrawSchema),
  walletController.withdraw,
);

