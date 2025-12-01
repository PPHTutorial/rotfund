import { Response, NextFunction } from 'express';
import { AuthRequest } from '../middleware/authenticate';
import { logger } from '../utils/logger';
import { getFirestore } from '../config/firebase.config';
import { AppError } from '../middleware/errorHandler';

export const transactionController = {
  getTransactions: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      if (!req.user) {
        throw new Error('User not authenticated');
      }

      const firestore = getFirestore();
      const { limit = 50, offset = 0, type, status } = req.query;

      let query = firestore
        .collection('transactions')
        .where('userId', '==', req.user.uid)
        .orderBy('createdAt', 'desc')
        .limit(Number(limit))
        .offset(Number(offset));

      if (type) {
        query = query.where('type', '==', type) as any;
      }

      if (status) {
        query = query.where('status', '==', status) as any;
      }

      const snapshot = await query.get();
      const transactions = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      logger.info('Transactions retrieved', {
        userId: req.user.uid,
        count: transactions.length,
      });

      res.status(200).json({
        success: true,
        data: {
          transactions,
          pagination: {
            limit: Number(limit),
            offset: Number(offset),
            total: transactions.length,
          },
        },
      });
    } catch (error: any) {
      logger.error('Error getting transactions:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 500;
      appError.isOperational = true;
      next(appError);
    }
  },

  createTransaction: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      if (!req.user) {
        throw new Error('User not authenticated');
      }

      const { type, amount, currency, description, recipientId } = req.body;

      const firestore = getFirestore();
      const userRef = firestore.collection('users').doc(req.user.uid);
      const userDoc = await userRef.get();

      if (!userDoc.exists) {
        throw new Error('User not found');
      }

      const userData = userDoc.data();
      const currentBalance = userData?.balance || 0;

      // Validate transaction based on type
      if (type === 'withdrawal' || type === 'transfer' || type === 'payment') {
        if (currentBalance < amount) {
          throw new Error('Insufficient balance');
        }
      }

      // Create transaction document
      const transactionRef = firestore.collection('transactions').doc();
      const transactionData = {
        id: transactionRef.id,
        userId: req.user.uid,
        type,
        amount: Number(amount),
        currency,
        description: description || '',
        recipientId: recipientId || null,
        status: 'pending',
        createdAt: new Date(),
        updatedAt: new Date(),
      };

      await transactionRef.set(transactionData);

      // Update user balance
      let newBalance = currentBalance;
      if (type === 'deposit') {
        newBalance = currentBalance + Number(amount);
      } else if (type === 'withdrawal' || type === 'transfer' || type === 'payment') {
        newBalance = currentBalance - Number(amount);
      }

      await userRef.update({
        balance: newBalance,
        updatedAt: new Date(),
      });

      // Update transaction status to completed
      await transactionRef.update({
        status: 'completed',
        updatedAt: new Date(),
      });

      logger.info('Transaction created successfully', {
        transactionId: transactionRef.id,
        userId: req.user.uid,
        type,
        amount,
      });

      res.status(201).json({
        success: true,
        message: 'Transaction created successfully',
        data: {
          transaction: {
            ...transactionData,
            status: 'completed',
          },
          newBalance,
        },
      });
    } catch (error: any) {
      logger.error('Error creating transaction:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 400;
      appError.isOperational = true;
      next(appError);
    }
  },

  getTransactionById: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      if (!req.user) {
        throw new Error('User not authenticated');
      }

      const { id } = req.params;
      const firestore = getFirestore();
      const transactionDoc = await firestore.collection('transactions').doc(id).get();

      if (!transactionDoc.exists) {
        throw new Error('Transaction not found');
      }

      const transactionData = transactionDoc.data();

      // Verify transaction belongs to user
      if (transactionData?.userId !== req.user.uid) {
        throw new Error('Unauthorized access to transaction');
      }

      logger.info('Transaction retrieved', {
        transactionId: id,
        userId: req.user.uid,
      });

      res.status(200).json({
        success: true,
        data: {
          transaction: {
            id: transactionDoc.id,
            ...transactionData,
          },
        },
      });
    } catch (error: any) {
      logger.error('Error getting transaction:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 404;
      appError.isOperational = true;
      next(appError);
    }
  },
};
