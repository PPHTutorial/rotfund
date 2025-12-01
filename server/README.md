# Rotfund Backend Server

Secure backend server for Rotfund financial application.

## Features

- **Security**: Helmet, CORS, rate limiting, JWT authentication
- **Validation**: Zod schema validation
- **Logging**: Winston logger
- **Type Safety**: TypeScript
- **Best Practices**: Express best practices, error handling

## Setup

1. Install dependencies:
```bash
npm install
```

2. Copy `.env.example` to `.env` and fill in your configuration:
```bash
cp .env.example .env
```

3. Run in development mode:
```bash
npm run dev
```

4. Build for production:
```bash
npm run build
npm start
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user
- `POST /api/auth/logout` - Logout user
- `POST /api/auth/refresh-token` - Refresh JWT token

### Transactions
- `GET /api/transactions` - Get user transactions
- `POST /api/transactions` - Create new transaction
- `GET /api/transactions/:id` - Get transaction by ID

### KYC
- `POST /api/kyc/submit` - Submit KYC documents
- `GET /api/kyc/status` - Get KYC status

### Flutterwave
- `POST /api/flutterwave/verify` - Verify payment
- `POST /api/flutterwave/webhook` - Handle webhook

## Security

- All routes are protected with authentication middleware
- Rate limiting on all endpoints
- Input validation with Zod
- Secure headers with Helmet
- CORS configured for allowed origins only

