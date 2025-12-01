import { z } from 'zod';

export const payContributionSchema = z.object({
  body: z.object({
    contributionId: z.string().min(1, 'Contribution ID is required'),
    paymentMethod: z.enum(['momo', 'card', 'bank_transfer']),
    momoNumber: z.string().optional(),
    momoProvider: z.enum(['MTN', 'Vodafone', 'AirtelTigo']).optional(),
  }),
});

