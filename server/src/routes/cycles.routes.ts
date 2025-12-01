import { Router } from 'express';
import { authenticate } from '../middleware/authenticate';
import { cycleController } from '../controllers/cycle.controller';

export const cycleRoutes = Router();

// All cycle routes require authentication
cycleRoutes.use(authenticate);

cycleRoutes.get('/group/:groupId', cycleController.getGroupCycles);
cycleRoutes.get('/:id', cycleController.getCycleById);
cycleRoutes.get('/:id/summary', cycleController.getCycleSummary);

