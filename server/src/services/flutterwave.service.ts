import axios from 'axios';
import crypto from 'crypto';
import { logger } from '../utils/logger';

const FLUTTERWAVE_SECRET_KEY = process.env.FLUTTERWAVE_SECRET_KEY || '';
const FLUTTERWAVE_PUBLIC_KEY = process.env.FLUTTERWAVE_PUBLIC_KEY || '';
const FLUTTERWAVE_BASE_URL = 'https://api.flutterwave.com/v3';

export interface FlutterwaveVerifyResponse {
  status: string;
  message: string;
  data: {
    id: number;
    tx_ref: string;
    flw_ref: string;
    device_fingerprint: string;
    amount: number;
    currency: string;
    charged_amount: number;
    app_fee: number;
    merchant_fee: number;
    processor_response: string;
    auth_model: string;
    card: {
      first_6digits: string;
      last_4digits: string;
      issuer: string;
      country: string;
      type: string;
      token: string;
      expiry: string;
    };
    created_at: string;
    account_id: number;
    customer: {
      id: number;
      name: string;
      phone_number: string;
      email: string;
      created_at: string;
    };
  };
}

export const verifyFlutterwaveTransaction = async (
  transactionId: string,
): Promise<FlutterwaveVerifyResponse> => {
  try {
    const response = await axios.get(
      `${FLUTTERWAVE_BASE_URL}/transactions/${transactionId}/verify`,
      {
        headers: {
          Authorization: `Bearer ${FLUTTERWAVE_SECRET_KEY}`,
          'Content-Type': 'application/json',
        },
      },
    );

    if (response.data.status === 'success') {
      logger.info('Flutterwave transaction verified', { transactionId });
      return response.data;
    }

    throw new Error(response.data.message || 'Transaction verification failed');
  } catch (error: any) {
    logger.error('Error verifying Flutterwave transaction:', error);
    throw new Error(
      error.response?.data?.message || 'Failed to verify transaction',
    );
  }
};

export const verifyWebhookSignature = (
  payload: string,
  signature: string,
  secret: string,
): boolean => {
  try {
    const hash = crypto
      .createHmac('sha256', secret)
      .update(payload)
      .digest('hex');

    return hash === signature;
  } catch (error) {
    logger.error('Error verifying webhook signature:', error);
    return false;
  }
};

export const getFlutterwavePublicKey = (): string => {
  return FLUTTERWAVE_PUBLIC_KEY;
};

