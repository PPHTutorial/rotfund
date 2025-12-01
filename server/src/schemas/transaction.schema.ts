import { z } from 'zod';

export const createTransactionSchema = z.object({
  body: z.object({
    type: z.enum(['deposit', 'withdrawal', 'transfer', 'payment']),
    amount: z.number().positive('Amount must be positive'),
    currency: z.string().length(3, 'Currency must be 3 characters'),
    description: z.string().optional(),
    recipientId: z.string().optional(),
  }),
});

