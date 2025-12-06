import { z } from 'zod';

const residenceDataSchema = z.object({
  formatted_address: z.string().optional(),
  house_number: z.string().optional(),
  road: z.string().optional(),
  neighbourhood: z.string().optional(),
  town: z.string().optional(),
  village: z.string().optional(),
  county: z.string().optional(),
  state: z.string().optional(),
  state_district: z.string().optional(),
  postcode: z.string().optional(),
  country: z.string().optional(),
  country_code: z.string().optional(),
}).optional();

const locationDataSchema = z.object({
  ip: z.string().optional(),
  is_eu: z.boolean().optional(),
  city: z.string().optional(),
  region: z.string().optional(),
  region_code: z.string().optional(),
  region_type: z.string().optional(),
  country_name: z.string().optional(),
  country_code: z.string().optional(),
  continent_name: z.string().optional(),
  continent_code: z.string().optional(),
  latitude: z.number().optional(),
  longitude: z.number().optional(),
  postal: z.string().nullable().optional(),
  calling_code: z.string().optional(),
  flag: z.string().optional(),
  emoji_flag: z.string().optional(),
  emoji_unicode: z.string().optional(),
  languages: z.array(z.any()).optional(),
  currency: z.record(z.any()).optional(),
  time_zone: z.record(z.any()).optional(),
  residence: residenceDataSchema,
  accuracy_radius: z.number().optional(),
}).optional();

export const registerSchema = z.object({
  body: z.object({
    email: z.string().email('Invalid email address'),
    password: z.string().min(8, 'Password must be at least 8 characters'),
    fullName: z.string().min(2, 'Full name is required'),
    phoneNumber: z.string().regex(/^\+?[1-9]\d{1,14}$/, 'Invalid phone number'),
    locationData: locationDataSchema,
  }),
});

export const loginSchema = z.object({
  body: z.object({
    email: z.string().email('Invalid email address'),
    password: z.string().min(1, 'Password is required'),
  }),
});

