import { logger } from './logger';

interface EnvConfig {
  [key: string]: {
    required: boolean;
    type: 'string' | 'number' | 'boolean';
    default?: any;
    validator?: (value: any) => boolean;
  };
}

const envConfig: EnvConfig = {
  PORT: {
    required: false,
    type: 'number',
    default: 3000,
  },
  NODE_ENV: {
    required: true,
    type: 'string',
    validator: (value) => ['development', 'production', 'test'].includes(value),
  },
  JWT_SECRET: {
    required: true,
    type: 'string',
    validator: (value) => value.length >= 32,
  },
  JWT_EXPIRES_IN: {
    required: false,
    type: 'string',
    default: '7d',
  },
  FIREBASE_PROJECT_ID: {
    required: true,
    type: 'string',
  },
  FIREBASE_PRIVATE_KEY: {
    required: true,
    type: 'string',
    validator: (value) => value.includes('BEGIN PRIVATE KEY'),
  },
  FIREBASE_CLIENT_EMAIL: {
    required: true,
    type: 'string',
    validator: (value) => value.includes('@') && value.includes('.iam.gserviceaccount.com'),
  },
  FLUTTERWAVE_SECRET_KEY: {
    required: true,
    type: 'string',
  },
  FLUTTERWAVE_PUBLIC_KEY: {
    required: true,
    type: 'string',
  },
  FLUTTERWAVE_SECRET_HASH: {
    required: true,
    type: 'string',
  },
  ALLOWED_ORIGINS: {
    required: true,
    type: 'string',
  },
};

export const validateEnv = (): void => {
  const errors: string[] = [];
  const warnings: string[] = [];

  for (const [key, config] of Object.entries(envConfig)) {
    const value = process.env[key];

    if (config.required && !value) {
      errors.push(`Missing required environment variable: ${key}`);
      continue;
    }

    if (!value && config.default !== undefined) {
      process.env[key] = String(config.default);
      continue;
    }

    if (value) {
      // Type validation
      if (config.type === 'number' && isNaN(Number(value))) {
        errors.push(`Invalid type for ${key}: expected number, got ${typeof value}`);
        continue;
      }

      if (config.type === 'boolean' && !['true', 'false'].includes(value.toLowerCase())) {
        errors.push(`Invalid type for ${key}: expected boolean, got ${value}`);
        continue;
      }

      // Custom validator
      if (config.validator && !config.validator(value)) {
        errors.push(`Invalid value for ${key}: validation failed`);
        continue;
      }
    }
  }

  // Security warnings
  if (process.env.NODE_ENV === 'production') {
    if (process.env.JWT_SECRET && process.env.JWT_SECRET.length < 32) {
      warnings.push('JWT_SECRET should be at least 32 characters long in production');
    }

    if (process.env.ALLOWED_ORIGINS?.includes('localhost')) {
      warnings.push('ALLOWED_ORIGINS should not include localhost in production');
    }
  }

  if (errors.length > 0) {
    logger.error('Environment validation failed:', { errors });
    throw new Error(`Environment validation failed:\n${errors.join('\n')}`);
  }

  if (warnings.length > 0) {
    logger.warn('Environment validation warnings:', { warnings });
  }

  logger.info('Environment variables validated successfully');
};

