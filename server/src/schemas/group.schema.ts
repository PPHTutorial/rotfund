import { z } from 'zod';

export const createGroupSchema = z.object({
  body: z.object({
    name: z.string().min(3, 'Group name must be at least 3 characters'),
    description: z.string().optional(),
    cycleType: z.enum(['weekly', 'biweekly', 'monthly']),
    contributionAmount: z.number().positive('Contribution amount must be positive'),
    cycleLength: z.number().int().min(2).max(52),
    requiresApproval: z.boolean().optional(),
  }),
});

export const joinGroupSchema = z.object({
  body: z.object({
    inviteLink: z.string().min(1, 'Invite link is required'),
  }),
});

