import { z } from 'zod';

export const requestLoanSchema = z.object({
  body: z.object({
    groupId: z.string().min(1, 'Group ID is required'),
    cycleId: z.string().min(1, 'Cycle ID is required'),
    requestedAmount: z.number().positive('Requested amount must be positive'),
    requiresGroupGuarantee: z.boolean().optional(),
    guarantorIds: z.array(z.string()).optional(),
  }),
});

export const approveLoanSchema = z.object({
  body: z.object({
    loanId: z.string().min(1, 'Loan ID is required'),
    approvedAmount: z.number().positive().optional(),
  }),
});

