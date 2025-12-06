# Firestore Setup Guide

This guide covers setting up Firestore indexes, security rules, and storage permissions for the Rotfund application.

## 📋 Table of Contents

1. [Firestore Indexes](#firestore-indexes)
2. [Security Rules](#security-rules)
3. [Storage Rules](#storage-rules)
4. [Deployment](#deployment)
5. [Troubleshooting](#troubleshooting)

## 🔍 Firestore Indexes

### Overview

Firestore requires composite indexes for queries that:
- Use multiple `where` clauses
- Combine `where` clauses with `orderBy`
- Use range queries (`>`, `<`, `>=`, `<=`) with `orderBy`

### Required Indexes

All required indexes are defined in `firestore.indexes.json`. The following collections require indexes:

#### 1. **wallet_transactions**
- `userId` + `createdAt` (descending)
- `userId` + `groupId` + `createdAt` (descending)
- `userId` + `type` + `createdAt` (descending)
- `userId` + `groupId` + `type` + `createdAt` (descending)
- `userId` + `status` + `createdAt` (ascending)
- `userId` + `groupId` + `status` + `createdAt` (ascending)
- `userId` + `createdAt` (ascending) - for range queries

#### 2. **groups**
- `memberIds` (arrayContains) + `createdAt` (descending)
- `isActive` + `createdAt` (descending)

#### 3. **loans**
- `userId` + `createdAt` (descending)
- `status` + `createdAt` (descending)

#### 4. **fraud_events**
- `userId` + `timestamp` (descending)

#### 5. **security_events**
- `userId` + `type` + `timestamp` (ascending)

#### 6. **users**
- `status` + `createdAt` (descending)

#### 7. **kyc_verifications**
- `status` + `submittedAt` (descending)

#### 8. **disputes**
- `status` + `createdAt` (descending)

### Deploying Indexes

#### Option 1: Using Firebase CLI (Recommended)

```bash
# Install Firebase CLI if not already installed
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase in your project (if not already done)
firebase init firestore

# Deploy indexes
firebase deploy --only firestore:indexes
```

#### Option 2: Using Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Navigate to **Firestore Database** → **Indexes**
4. Click **Create Index**
5. For each index in `firestore.indexes.json`:
   - Select the collection group
   - Add fields in the specified order
   - Set order (ASCENDING/DESCENDING) for each field
   - Click **Create**

#### Option 3: Automatic Index Creation

When you run a query that requires an index, Firestore will:
1. Return an error with a link to create the index
2. Click the link to automatically create the index in the Firebase Console

**Note:** Automatic index creation can take several minutes. It's better to deploy indexes proactively.

### Verifying Indexes

After deployment, verify indexes are created:

```bash
# List all indexes
firebase firestore:indexes
```

Or check in Firebase Console:
- **Firestore Database** → **Indexes** → View all indexes

## 🔒 Security Rules

### Overview

Firestore security rules control who can read and write data. Rules are defined in `firestore.rules`.

### Collections and Permissions

#### **users**
- **Read:** Users can read their own data
- **Create:** Authenticated users can create their own user document
- **Update:** Users can update their own data (except `uid`, `email`, `createdAt`)
- **Delete:** Not allowed

#### **wallet_transactions**
- **Read:** Users can read their own transactions
- **Create:** Authenticated users can create transactions for themselves
- **Update:** Users can update status of their own transactions
- **Delete:** Not allowed

#### **groups**
- **Read:** Members and admins can read group data
- **Create:** Authenticated users can create groups (as admin)
- **Update:** Admins and members can update group data (except `adminId`, `createdAt`)
- **Delete:** Not allowed

#### **loans**
- **Read:** Users can read their own loans
- **Create:** Authenticated users can create loan requests
- **Update:** Users can update status and repayment info
- **Delete:** Not allowed

#### **fraud_events**
- **Read:** Users can read their own fraud events
- **Create/Update/Delete:** Only server can modify

#### **security_events**
- **Read:** Users can read their own security events
- **Create:** Authenticated users can create security events
- **Update/Delete:** Not allowed (immutable)

#### **kyc_verifications**
- **Read:** Users can read their own KYC data
- **Create:** Authenticated users can submit KYC documents
- **Update:** Users can update status (admin approval handled server-side)
- **Delete:** Not allowed

### Deploying Security Rules

```bash
# Deploy rules
firebase deploy --only firestore:rules
```

Or use Firebase Console:
1. Go to **Firestore Database** → **Rules**
2. Copy content from `firestore.rules`
3. Click **Publish**

### Testing Rules

Use Firebase Console Rules Playground:
1. Go to **Firestore Database** → **Rules**
2. Click **Rules Playground**
3. Test different scenarios:
   - Authenticated vs unauthenticated users
   - Owner vs non-owner access
   - Create/update/delete operations

## 📦 Storage Rules

### Overview

Firebase Storage rules control file uploads and access. Rules are defined in `storage.rules`.

### Storage Paths

#### **kyc/{userId}/**
- **Purpose:** KYC document uploads (selfie, ID front/back)
- **Permissions:** Users can upload/read their own documents
- **Constraints:**
  - File type: Images only (`image/*`)
  - Max size: 5MB
  - File naming: Must match pattern `*_selfie_*`, `*_id_front_*`, or `*_id_back_*`

#### **profiles/{userId}/**
- **Purpose:** User profile images
- **Permissions:** Public read, owner write
- **Constraints:**
  - File type: Images only
  - Max size: 5MB

#### **receipts/{userId}/**
- **Purpose:** Transaction receipts
- **Permissions:** Users can upload/read their own receipts
- **Constraints:**
  - File type: Images only
  - Max size: 5MB

### Deploying Storage Rules

```bash
# Deploy storage rules
firebase deploy --only storage
```

Or use Firebase Console:
1. Go to **Storage** → **Rules**
2. Copy content from `storage.rules`
3. Click **Publish**

## 🚀 Deployment

### Complete Deployment

Deploy all Firestore configurations at once:

```bash
# Deploy indexes and rules
firebase deploy --only firestore

# Deploy storage rules
firebase deploy --only storage

# Or deploy everything
firebase deploy
```

### Deployment Checklist

- [ ] Firestore indexes deployed
- [ ] Firestore security rules deployed
- [ ] Storage rules deployed
- [ ] Indexes verified in Firebase Console
- [ ] Rules tested in Rules Playground
- [ ] Test queries work without index errors

## 🐛 Troubleshooting

### Common Issues

#### 1. **Index Missing Error**

**Error:** `The query requires an index`

**Solution:**
1. Check the error message for the index link
2. Click the link to create the index automatically
3. Or manually create the index using `firestore.indexes.json`
4. Wait for index to build (can take several minutes)

#### 2. **Permission Denied Error**

**Error:** `PERMISSION_DENIED: Missing or insufficient permissions`

**Solution:**
1. Check if user is authenticated
2. Verify security rules allow the operation
3. Check if user owns the resource (for owner-based rules)
4. Test rules in Rules Playground

#### 3. **Storage Upload Fails**

**Error:** `storage/unauthorized` or `storage/unknown`

**Solution:**
1. Verify storage rules allow the operation
2. Check file type matches allowed types
3. Verify file size is under 5MB
4. Check file path matches allowed patterns

#### 4. **Index Build Timeout**

**Issue:** Index takes too long to build

**Solution:**
1. Large collections take longer to index
2. Wait up to 24 hours for large collections
3. Check index status in Firebase Console
4. Consider optimizing queries to reduce index requirements

### Debugging Tips

1. **Enable Firestore Logging:**
   ```dart
   FirebaseFirestore.instance.settings = Settings(
     persistenceEnabled: true,
   );
   ```

2. **Check Rules Simulator:**
   - Use Firebase Console Rules Playground
   - Test different user scenarios

3. **Monitor Index Status:**
   - Check Firebase Console → Firestore → Indexes
   - Look for "Building" or "Enabled" status

4. **Review Error Messages:**
   - Firestore errors include helpful links
   - Storage errors specify which rule failed

## 📚 Additional Resources

- [Firestore Indexes Documentation](https://firebase.google.com/docs/firestore/query-data/indexing)
- [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/get-started)
- [Storage Security Rules](https://firebase.google.com/docs/storage/security)
- [Firebase CLI Reference](https://firebase.google.com/docs/cli)

## ✅ Verification

After setup, verify everything works:

1. **Test Queries:**
   ```dart
   // Should work without index errors
   final transactions = await FirebaseFirestore.instance
       .collection('wallet_transactions')
       .where('userId', isEqualTo: userId)
       .orderBy('createdAt', descending: true)
       .limit(10)
       .get();
   ```

2. **Test Rules:**
   - Try reading/writing as different users
   - Test authenticated vs unauthenticated access

3. **Test Storage:**
   - Upload KYC documents
   - Upload profile images
   - Verify file size and type restrictions work

---

**Last Updated:** 2025-01-02
**Maintained by:** Rotfund Development Team

