import { Router } from 'express';
import { authenticate } from '../middleware/authenticate';
import { transactionRateLimiter } from '../middleware/rateLimiter';
import { validateRequest } from '../middleware/validateRequest';
import { createTransactionSchema } from '../schemas/transaction.schema';
import { transactionController } from '../controllers/transaction.controller';

export const transactionRoutes = Router();

// All transaction routes require authentication
transactionRoutes.use(authenticate);

transactionRoutes.get('/', transactionController.getTransactions);
transactionRoutes.post(
  '/',
  transactionRateLimiter,
  validateRequest(createTransactionSchema),
  transactionController.createTransaction,
);
transactionRoutes.get('/:id', transactionController.getTransactionById);

