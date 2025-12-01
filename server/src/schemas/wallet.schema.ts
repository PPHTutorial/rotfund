import { z } from 'zod';

export const depositSchema = z.object({
  body: z.object({
    amount: z.number().positive('Amount must be positive'),
    paymentMethod: z.enum(['momo', 'card', 'bank_transfer']),
    momoNumber: z.string().optional(),
  }),
});

export const withdrawSchema = z.object({
  body: z.object({
    amount: z.number().positive('Amount must be positive'),
    momoNumber: z.string().min(1, 'MoMo number is required'),
    momoProvider: z.enum(['MTN', 'Vodafone', 'AirtelTigo']),
  }),
});

