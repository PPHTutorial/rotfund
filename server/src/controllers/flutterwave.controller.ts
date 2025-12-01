import { Response, NextFunction } from 'express';
import { AuthRequest } from '../middleware/authenticate';
import { logger } from '../utils/logger';
import {
  verifyFlutterwaveTransaction,
  verifyWebhookSignature,
} from '../services/flutterwave.service';
import { getFirestore } from '../config/firebase.config';
import { AppError } from '../middleware/errorHandler';

export const flutterwaveController = {
  verifyPayment: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { transactionId, txRef } = req.body;

      if (!transactionId && !txRef) {
        throw new Error('Transaction ID or transaction reference is required');
      }

      // Verify transaction with Flutterwave
      const verificationResult = await verifyFlutterwaveTransaction(
        transactionId || txRef,
      );

      if (verificationResult.status !== 'success') {
        throw new Error('Transaction verification failed');
      }

      const transactionData = verificationResult.data;

      // Update transaction in Firestore
      if (req.user) {
        const firestore = getFirestore();
        await firestore.collection('transactions').doc(transactionData.tx_ref).set(
          {
            userId: req.user.uid,
            transactionId: transactionData.id.toString(),
            txRef: transactionData.tx_ref,
            flwRef: transactionData.flw_ref,
            amount: transactionData.amount,
            currency: transactionData.currency,
            status: transactionData.status || 'successful',
            customer: transactionData.customer,
            createdAt: new Date(transactionData.created_at),
            verifiedAt: new Date(),
          },
          { merge: true },
        );

        // Update user balance if needed
        const userRef = firestore.collection('users').doc(req.user.uid);
        const userDoc = await userRef.get();
        const currentBalance = userDoc.data()?.balance || 0;

        if (transactionData.status === 'successful') {
          await userRef.update({
            balance: currentBalance + transactionData.amount,
            updatedAt: new Date(),
          });
        }
      }

      logger.info('Payment verified successfully', {
        transactionId: transactionData.id,
        txRef: transactionData.tx_ref,
      });

      res.status(200).json({
        success: true,
        message: 'Payment verified successfully',
        data: {
          transaction: transactionData,
        },
      });
    } catch (error: any) {
      logger.error('Error verifying payment:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 400;
      appError.isOperational = true;
      next(appError);
    }
  },

  handleWebhook: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const signature = req.headers['verif-hash'] as string;
      const secret = process.env.FLUTTERWAVE_SECRET_HASH || '';

      if (!signature) {
        throw new Error('Webhook signature is missing');
      }

      // Verify webhook signature
      const payload = JSON.stringify(req.body);
      const isValid = verifyWebhookSignature(payload, signature, secret);

      if (!isValid) {
        logger.warn('Invalid webhook signature');
        throw new Error('Invalid webhook signature');
      }

      const event = req.body;

      // Handle different webhook events
      switch (event.event) {
        case 'charge.completed':
          // Update transaction status
          const firestore = getFirestore();
          if (event.data?.tx_ref) {
            await firestore
              .collection('transactions')
              .doc(event.data.tx_ref)
              .update({
                status: event.data.status,
                updatedAt: new Date(),
                webhookReceivedAt: new Date(),
              });
          }
          break;

        default:
          logger.info('Unhandled webhook event', { event: event.event });
      }

      logger.info('Flutterwave webhook processed successfully', {
        event: event.event,
        txRef: event.data?.tx_ref,
      });

      res.status(200).json({
        success: true,
        message: 'Webhook processed',
      });
    } catch (error: any) {
      logger.error('Error handling webhook:', error);
      const appError: AppError = error;
      appError.statusCode = appError.statusCode || 400;
      appError.isOperational = true;
      next(appError);
    }
  },
};
