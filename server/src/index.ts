import express, { Express, Request, Response } from 'express';
import helmet from 'helmet';
import cors from 'cors';
import compression from 'compression';
import morgan from 'morgan';
import dotenv from 'dotenv';
import session from 'express-session';
import { errorHandler } from './middleware/errorHandler';
import { rateLimiter } from './middleware/rateLimiter';
import { securityMiddleware, requestSizeLimiter } from './middleware/security.middleware';
import { checkTokenBlacklist } from './middleware/tokenBlacklist.middleware';
import { logger } from './utils/logger';
import { initializeFirebaseAdmin } from './config/firebase.config';
import { validateEnv } from './utils/env.validator';
import { initializeMaxMind } from './services/geolocation.service';
import { authRoutes } from './routes/auth.routes';
import { transactionRoutes } from './routes/transaction.routes';
import { kycRoutes } from './routes/kyc.routes';
import { flutterwaveRoutes } from './routes/flutterwave.routes';
import { groupRoutes } from './routes/groups.routes';
import { contributionRoutes } from './routes/contributions.routes';
import { loanRoutes } from './routes/loans.routes';
import { walletRoutes } from './routes/wallet.routes';
import { payoutRoutes } from './routes/payouts.routes';
import { cycleRoutes } from './routes/cycles.routes';
import { adminRoutes } from './routes/admin.routes';
import { geolocationRoutes } from './routes/geolocation.routes';
import { verificationRoutes } from './routes/verification.routes';
import { verifyEmailTransporter } from './services/email.service';

// Load environment variables
dotenv.config();

// Validate environment variables
validateEnv();

// Initialize Firebase Admin
initializeFirebaseAdmin();

// Initialize MaxMind GeoIP2
initializeMaxMind().catch((error) => {
  logger.error('Failed to initialize MaxMind:', error);
});

// Verify email transporter
verifyEmailTransporter().catch((error) => {
  logger.error('Failed to verify email transporter:', error);
});

const app: Express = express();
const PORT = process.env.PORT || 3000;

// Trust proxy for correct IP detection (important for X-Forwarded-For headers)
// Set to 1 to trust only the first proxy (nginx, load balancer, etc.)
// This is more secure than 'true' which trusts all proxies and allows IP spoofing
// In production behind a reverse proxy, set to 1
// In development, set to 1 if behind a proxy, or false if direct connection
app.set('trust proxy', process.env.TRUST_PROXY === 'false' ? false : 1);

// Session middleware (for CSRF protection)
app.use(
  session({
    secret: process.env.SESSION_SECRET || 'change-this-in-production',
    resave: false,
    saveUninitialized: false,
    cookie: {
      secure: process.env.NODE_ENV === 'production',
      httpOnly: true,
      maxAge: 24 * 60 * 60 * 1000, // 24 hours
      sameSite: 'strict',
    },
    name: 'rotfund.sid', // Don't use default session name
  }),
);

// Security middleware
app.use(
  helmet({
    contentSecurityPolicy: {
      directives: {
        defaultSrc: ["'self'"],
        styleSrc: ["'self'", "'unsafe-inline'"],
        scriptSrc: ["'self'"],
        imgSrc: ["'self'", 'data:', 'https:'],
      },
    },
    hsts: {
      maxAge: 31536000,
      includeSubDomains: true,
      preload: true,
    },
  }),
);

app.use(
  cors({
    origin: process.env.ALLOWED_ORIGINS?.split(',') || ['http://localhost:3000'],
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH'],
    allowedHeaders: ['Content-Type', 'Authorization', 'X-CSRF-Token'],
  }),
);

// Additional security middleware
app.use(securityMiddleware);
app.use(requestSizeLimiter);
app.use(checkTokenBlacklist); // Check token blacklist before authentication

// Body parsing middleware
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Compression
app.use(compression());

// Logging
app.use(
  morgan('combined', {
    stream: {
      write: (message: string) => logger.info(message.trim()),
    },
  }),
);

// Rate limiting
app.use('/api/', rateLimiter);

// Health check
app.get('/health', (_req: Request, res: Response) => {
  res.status(200).json({
    status: 'ok',
    timestamp: new Date().toISOString(),
    service: 'rotfund-backend',
  });
});

// API Routes
app.use('/api/auth', authRoutes);
app.use('/api/transactions', transactionRoutes);
app.use('/api/kyc', kycRoutes);
app.use('/api/flutterwave', flutterwaveRoutes);
app.use('/api/groups', groupRoutes);
app.use('/api/contributions', contributionRoutes);
app.use('/api/loans', loanRoutes);
app.use('/api/wallet', walletRoutes);
app.use('/api/payouts', payoutRoutes);
app.use('/api/cycles', cycleRoutes);
app.use('/api/admin', adminRoutes);
app.use('/api/geolocation', geolocationRoutes);
app.use('/api/verification', verificationRoutes);

// 404 handler
app.use((_req: Request, res: Response) => {
  res.status(404).json({
    success: false,
    message: 'Route not found',
  });
});

// Error handler (must be last)
app.use(errorHandler);

// Start server
app.listen(PORT, () => {
  logger.info(`🚀 Rotfund Backend Server running on port ${PORT}`);
  logger.info(`Environment: ${process.env.NODE_ENV || 'development'}`);
});

export default app;
