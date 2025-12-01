import { z } from 'zod';

export const verifyPaymentSchema = z.object({
  body: z.object({
    transactionId: z.string().min(1, 'Transaction ID is required'),
    txRef: z.string().min(1, 'Transaction reference is required'),
  }),
});

