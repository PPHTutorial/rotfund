import { z } from 'zod';

export const processPayoutSchema = z.object({
  body: z.object({
    payoutId: z.string().min(1, 'Payout ID is required'),
    momoNumber: z.string().min(1, 'MoMo number is required'),
    momoProvider: z.enum(['MTN', 'Vodafone', 'AirtelTigo']),
  }),
});

