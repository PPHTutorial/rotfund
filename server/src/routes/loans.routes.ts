import { Router } from 'express';
import { authenticate } from '../middleware/authenticate';
import { validateRequest } from '../middleware/validateRequest';
import { requestLoanSchema, approveLoanSchema } from '../schemas/loan.schema';
import { loanController } from '../controllers/loan.controller';

export const loanRoutes = Router();

// All loan routes require authentication
loanRoutes.use(authenticate);

loanRoutes.post(
  '/request',
  validateRequest(requestLoanSchema),
  loanController.requestLoan,
);
loanRoutes.post(
  '/approve',
  validateRequest(approveLoanSchema),
  loanController.approveLoan,
);
loanRoutes.get('/', loanController.getUserLoans);
loanRoutes.get('/calculator', loanController.calculateLoan);
loanRoutes.get('/:id', loanController.getLoanById);

