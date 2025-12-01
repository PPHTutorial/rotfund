import { z } from 'zod';

export const updateUserStatusSchema = z.object({
  body: z.object({
    status: z.enum(['active', 'suspended', 'banned']),
    reason: z.string().optional(),
  }),
});

export const reviewKYCSchema = z.object({
  body: z.object({
    status: z.enum(['approved', 'rejected']),
    reason: z.string().optional(),
    notes: z.string().optional(),
  }),
});

export const updateGroupStatusSchema = z.object({
  body: z.object({
    status: z.enum(['active', 'suspended', 'archived']),
    reason: z.string().optional(),
  }),
});

export const createAnnouncementSchema = z.object({
  body: z.object({
    title: z.string().min(1, 'Title is required'),
    message: z.string().min(1, 'Message is required'),
    targetAudience: z.enum(['all', 'specific_groups', 'specific_users']).optional(),
    targetGroups: z.array(z.string()).optional(),
    targetUsers: z.array(z.string()).optional(),
    priority: z.enum(['low', 'medium', 'high']).optional(),
  }),
});

export const resolveDisputeSchema = z.object({
  body: z.object({
    resolution: z.string().min(1, 'Resolution is required'),
    action: z.enum(['refund', 'reject', 'partial_refund']).optional(),
    amount: z.number().optional(),
  }),
});

