import { Router } from 'express';
import { authenticate } from '../middleware/authenticate';
import { validateRequest } from '../middleware/validateRequest';
import { submitKYCSchema } from '../schemas/kyc.schema';
import { kycController } from '../controllers/kyc.controller';

export const kycRoutes = Router();

// All KYC routes require authentication
kycRoutes.use(authenticate);

kycRoutes.post(
  '/submit',
  validateRequest(submitKYCSchema),
  kycController.submitKYC,
);
kycRoutes.get('/status', kycController.getKYCStatus);

