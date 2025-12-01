import { Router } from 'express';
import { authenticate } from '../middleware/authenticate';
import { validateRequest } from '../middleware/validateRequest';
import { createGroupSchema, joinGroupSchema } from '../schemas/group.schema';
import { groupController } from '../controllers/group.controller';

export const groupRoutes = Router();

// All group routes require authentication
groupRoutes.use(authenticate);

groupRoutes.post(
  '/create',
  validateRequest(createGroupSchema),
  groupController.createGroup,
);

groupRoutes.post(
  '/join',
  validateRequest(joinGroupSchema),
  groupController.joinGroup,
);

groupRoutes.get('/', groupController.getUserGroups);
groupRoutes.get('/:id', groupController.getGroupById);
groupRoutes.post('/:id/approve-request', groupController.approveJoinRequest);
groupRoutes.put('/:id/rules', groupController.updateGroupRules);
groupRoutes.put('/:id/payout-order', groupController.updatePayoutOrder);

