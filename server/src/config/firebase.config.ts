import admin from 'firebase-admin';
import { logger } from '../utils/logger';

let initialized = false;

export const initializeFirebaseAdmin = () => {
  if (initialized) {
    logger.info('Firebase Admin already initialized');
    return;
  }

  try {
    const serviceAccount = {
      projectId: process.env.FIREBASE_PROJECT_ID,
      privateKey: process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n'),
      clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
    };

    if (!serviceAccount.projectId || !serviceAccount.privateKey || !serviceAccount.clientEmail) {
      throw new Error('Firebase Admin credentials are missing');
    }

    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount as admin.ServiceAccount),
    });

    initialized = true;
    logger.info('Firebase Admin initialized successfully');
  } catch (error) {
    logger.error('Error initializing Firebase Admin:', error);
    throw error;
  }
};

export const getFirebaseAdmin = () => {
  if (!initialized) {
    initializeFirebaseAdmin();
  }
  return admin;
};

export const getAuth = () => getFirebaseAdmin().auth();
export const getFirestore = () => getFirebaseAdmin().firestore();

