# Rotfund - Secure Financial Application

A comprehensive financial application built with Flutter, featuring secure payment processing, KYC verification, and real-time notifications.

## Features

### Core Features
- ✅ **Flutterwave Integration** - Secure payment processing
- ✅ **Firebase Services** - Authentication, Firestore, Storage, Functions, and Push Notifications
- ✅ **Riverpod State Management** - Modern, type-safe state management
- ✅ **KYC Verification** - Selfie, ID document, and combined verification
- ✅ **Push & Local Notifications** - Real-time updates and reminders
- ✅ **SMS Integration** - Nalo Solutions for SMS notifications
- ✅ **Biometric Authentication** - Secure device authentication
- ✅ **Theme Support** - Light and Dark themes with Material 3
- ✅ **Responsive Design** - Supports all screen sizes and densities
- ✅ **Security** - Encryption, secure storage, and best practices

### Backend Server
- ✅ **Express.js** - Secure REST API
- ✅ **TypeScript** - Type-safe backend code
- ✅ **Zod Validation** - Schema validation for all requests
- ✅ **JWT Authentication** - Secure token-based auth
- ✅ **Rate Limiting** - Protection against abuse
- ✅ **Helmet Security** - Security headers
- ✅ **Winston Logging** - Comprehensive logging

## Project Structure

```
rotfund/
├── lib/
│   ├── core/
│   │   ├── constants/       # App constants
│   │   ├── errors/          # Error handling
│   │   ├── providers/       # Riverpod providers
│   │   ├── services/        # Core services
│   │   ├── theme/           # Theme configuration
│   │   └── utils/           # Utility functions
│   └── features/            # Feature modules
│       └── splash/          # Splash screen
├── server/                  # Backend server
│   ├── src/
│   │   ├── controllers/     # Route controllers
│   │   ├── middleware/      # Express middleware
│   │   ├── routes/          # API routes
│   │   ├── schemas/         # Zod schemas
│   │   └── utils/           # Utility functions
│   └── package.json
└── android/                 # Android configuration
└── ios/                     # iOS configuration
```

## Setup Instructions

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Node.js (18 or higher)
- Firebase project
- Flutterwave account
- Nalo Solutions account

### Flutter App Setup

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Configure Environment Variables**
   - Copy `.env.example` to `.env`
   - Fill in your Firebase, Flutterwave, and Nalo credentials

3. **Firebase Setup**
   - Add `google-services.json` to `android/app/`
   - Add `GoogleService-Info.plist` to `ios/Runner/`
   - Configure Firebase in Firebase Console

4. **Run the App**
   ```bash
   flutter run
   ```

### Backend Server Setup

1. **Navigate to Server Directory**
   ```bash
   cd server
   ```

2. **Install Dependencies**
   ```bash
   npm install
   ```

3. **Configure Environment Variables**
   - Copy `server/.env.example` to `server/.env`
   - Fill in your configuration

4. **Run Development Server**
   ```bash
   npm run dev
   ```

5. **Build for Production**
   ```bash
   npm run build
   npm start
   ```

## Configuration

### Android Configuration
- **minSdk**: 24 (Android 7.0)
- **targetSdk**: 34 (Latest)
- **ProGuard**: Enabled for release builds
- **MultiDex**: Enabled

### iOS Configuration
- All required permissions configured
- Background modes enabled
- Face ID support configured

### Theme Configuration
- **Light Theme**: Primary color `#0xFFFB703`, Background 1-5% opacity
- **Dark Theme**: Primary color `#0xFF023047`, Background 100% opacity
- Material 3 design system

## Security Features

### Mobile App
- Secure storage for sensitive data
- Encryption utilities
- Biometric authentication
- Certificate pinning (to be configured)
- ProGuard/R8 code obfuscation

### Backend Server
- JWT authentication
- Rate limiting
- Input validation with Zod
- Security headers (Helmet)
- CORS configuration
- Request logging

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

## Development

### Code Generation
```bash
# Generate Riverpod providers
flutter pub run build_runner build --delete-conflicting-outputs

# Generate Hive adapters
flutter pub run build_runner build
```

### Testing
```bash
# Run Flutter tests
flutter test

# Run backend tests
cd server
npm test
```

## Best Practices

1. **Security First** - All sensitive operations go through the backend
2. **Type Safety** - Use TypeScript and Dart's type system
3. **Error Handling** - Comprehensive error handling throughout
4. **Logging** - Proper logging for debugging and monitoring
5. **Validation** - Validate all inputs on both client and server
6. **Responsive Design** - Support all screen sizes
7. **Accessibility** - Follow accessibility guidelines

## License

This project is proprietary and confidential.

## Support

For issues and questions, please contact the development team.
