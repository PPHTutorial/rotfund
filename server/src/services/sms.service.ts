import axios from 'axios';
import { logger } from '../utils/logger';

// Nalo Solutions SMS API configuration
const NALO_API_BASE_URL =
  'https://sms.nalosolutions.com/smsbackend/clientapi/Resl_Nalo/send-message/';
const NALO_API_KEY = process.env.NALO_API_KEY;
const NALO_SENDER_ID = process.env.NALO_SENDER_ID || 'Rotfund';

// Send SMS using Nalo Solutions API
export async function sendSMS(
  phoneNumber: string,
  message: string,
): Promise<{ success: boolean; error?: string }> {
  try {
    if (!NALO_API_KEY) {
      logger.error('Nalo API key not configured');
      return { success: false, error: 'SMS service not configured' };
    }

    // Clean and format phone number for Nalo Solutions
    // Remove all non-digit characters except +
    const cleanPhoneNumber = phoneNumber.replace(/[^\d+]/g, '');

    // Construct the GET URL with parameters for Nalo Solutions
    const apiUrl = new URL(NALO_API_BASE_URL);
    apiUrl.searchParams.append('key', NALO_API_KEY);
    apiUrl.searchParams.append('destination', cleanPhoneNumber);
    apiUrl.searchParams.append('source', NALO_SENDER_ID);
    apiUrl.searchParams.append('message', message);
    apiUrl.searchParams.append('type', '0');
    apiUrl.searchParams.append('dlr', '1');

    logger.info('Sending SMS to:', cleanPhoneNumber);

    // Send SMS via Nalo Solutions API (using GET method as per Next.js implementation)
    const response = await axios.get(apiUrl.toString(), {
      timeout: 10000, // 10 second timeout
    });

    // Nalo Solutions returns a plain text response, not JSON
    const responseText = response.data;

    // Check if the response indicates success
    // Nalo typically returns "1701" for success or error codes for failures
    const isSuccess =
      responseText.toString().includes('1701') ||
      responseText.toString().includes('success');

    if (!isSuccess) {
      logger.error('Nalo SMS API error:', responseText);

      // Map common error codes to user-friendly messages
      let errorMessage = 'Failed to send SMS';
      const responseStr = responseText.toString();
      if (responseStr.includes('1702')) {
        errorMessage = 'Invalid phone number';
      } else if (responseStr.includes('1703')) {
        errorMessage = 'Insufficient balance';
      } else if (responseStr.includes('1704')) {
        errorMessage = 'Invalid API configuration';
      } else if (responseStr.includes('1705')) {
        errorMessage = 'Message too long';
      } else if (responseStr.includes('1706')) {
        errorMessage = 'Invalid destination number';
      } else if (responseStr.includes('1708')) {
        errorMessage = 'Invalid delivery receipt configuration';
      }

      return { success: false, error: errorMessage };
    }

    logger.info('✅ SMS sent successfully:', {
      phoneNumber,
      response: responseText,
    });

    return { success: true };
  } catch (error) {
    logger.error('❌ SMS sending failed:', error);
    return {
      success: false,
      error: error instanceof Error ? error.message : 'Unknown error',
    };
  }
}

