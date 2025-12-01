import { z } from 'zod';

export const submitKYCSchema = z.object({
  body: z.object({
    selfieUrl: z.string().url('Invalid selfie URL'),
    idFrontUrl: z.string().url('Invalid ID front URL'),
    idBackUrl: z.string().url('Invalid ID back URL').optional(),
    documentType: z.enum(['national_id', 'passport', 'drivers_license']),
    documentNumber: z.string().min(5, 'Document number is required'),
  }),
});

