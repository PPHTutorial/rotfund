# Authentication Flow & API Endpoints

## Overview
The authentication system uses a dual approach:
1. **Firebase Auth** (client-side) - Handles user authentication
2. **Backend API** (server-side) - Generates JWT tokens and manages user data

## API Endpoints

### 1. Register User
- **Endpoint**: `POST /api/auth/register`
- **Request Body**:
  ```json
  {
    "email": "user@example.com",
    "password": "password123",
    "fullName": "John Doe",
    "phoneNumber": "+1234567890"
  }
  ```
- **Response**:
  ```json
  {
    "success": true,
    "message": "User registered successfully",
    "data": {
      "token": "jwt_token_here",
      "user": {
        "uid": "firebase_uid",
        "email": "user@example.com",
        "displayName": "John Doe"
      }
    }
  }
  ```
- **Validation** (server-side):
  - Email: Valid email format
  - Password: Minimum 8 characters
  - Full Name: Minimum 2 characters
  - Phone Number: Valid phone format (`/^\+?[1-9]\d{1,14}$/`)

### 2. Login User
- **Endpoint**: `POST /api/auth/login`
- **Request Body**:
  ```json
  {
    "email": "user@example.com",
    "password": "password123"
  }
  ```
- **Response**:
  ```json
  {
    "success": true,
    "message": "Login successful",
    "data": {
      "token": "jwt_token_here",
      "user": {
        "uid": "firebase_uid",
        "email": "user@example.com",
        "displayName": "John Doe"
      }
    }
  }
  ```
- **Validation** (server-side):
  - Email: Valid email format
  - Password: Required (minimum 1 character)

### 3. Google Sign-In
- **Endpoint**: `POST /api/auth/google`
- **Request Body**:
  ```json
  {
    "uid": "google_uid",
    "email": "user@gmail.com",
    "displayName": "John Doe"
  }
  ```
- **Response**:
  ```json
  {
    "success": true,
    "data": {
      "token": "jwt_token_here"
    }
  }
  ```

### 4. Logout
- **Endpoint**: `POST /api/auth/logout`
- **Headers**: `Authorization: Bearer <token>`
- **Response**:
  ```json
  {
    "success": true,
    "message": "Logout successful"
  }
  ```

## Client-Side Flow

### Registration Flow
1. User fills form: Full Name, Email, Phone, Password
2. Client calls `UserManagementService.register()` → Creates Firebase Auth user
3. Client calls `ApiClient.post('/api/auth/register')` → Gets JWT token
4. Token saved to secure storage
5. User redirected to home

### Login Flow
1. User enters Email and Password
2. Client calls `UserManagementService.login()` → Authenticates with Firebase
3. Client calls `ApiClient.post('/api/auth/login')` → Gets JWT token
4. Token saved to secure storage
5. User redirected to home

### Google Sign-In Flow
1. User taps "Sign In with Google"
2. Client calls `UserManagementService.signInWithGoogle()` → Google OAuth
3. Client calls `ApiClient.post('/api/auth/google')` → Gets JWT token
4. Token saved to secure storage
5. User redirected to home

## UI Components

### Login Page (`login_page.dart`)
- **Fields**: Email, Password (with reveal button)
- **Features**: Forgot Password link, Sign Up link
- **Design**: Icon, title, subtitle, form fields, button

### Register Page (`register_page.dart`)
- **Fields**: Full Name, Email, Phone, Password (with reveal button)
- **Features**: Terms & Conditions checkbox, Sign In link
- **Design**: Matches login page design exactly

## Security Features

1. **Password Requirements**:
   - Minimum 8 characters (registration)
   - Minimum 6 characters (login validation)
   - Password reveal toggle for better UX

2. **Token Management**:
   - JWT tokens stored in secure storage
   - Tokens automatically added to API requests
   - Token refresh mechanism available

3. **Rate Limiting**:
   - Auth endpoints protected with rate limiting
   - Prevents brute force attacks

4. **Input Validation**:
   - Client-side validation (immediate feedback)
   - Server-side validation (Zod schemas)
   - Email format validation
   - Phone number format validation

## Error Handling

- Client-side errors displayed via `ErrorHandler.showError()`
- Server errors returned with appropriate status codes
- Network errors handled gracefully
- Firebase errors caught and displayed user-friendly messages

## Notes

- Firebase Auth handles actual authentication
- Backend API generates JWT tokens for API access
- Both systems work together for complete auth flow
- Password confirmation removed from UI (single password field with reveal button)

