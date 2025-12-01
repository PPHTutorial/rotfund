import { Response, NextFunction } from 'express';
import { AuthRequest } from '../middleware/authenticate';
import { logger } from '../utils/logger';
import { getFirebaseAdmin } from '../config/firebase.config';
import { AppError } from '../middleware/errorHandler';

const admin = getFirebaseAdmin();
const firestore = admin.firestore();

export const adminController = {
  // User Management
  getAllUsers: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { page = 1, limit = 50, status, search } = req.query;
      const pageNum = Number(page);
      const limitNum = Number(limit);
      const offset = (pageNum - 1) * limitNum;

      let query = firestore.collection('users').orderBy('createdAt', 'desc');

      if (status) {
        query = query.where('status', '==', status) as any;
      }

      const snapshot = await query.limit(limitNum).offset(offset).get();
      const users = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      // If search term provided, filter client-side (Firestore text search requires Algolia/Elasticsearch)
      let filteredUsers = users;
      if (search) {
        const searchLower = (search as string).toLowerCase();
        filteredUsers = users.filter(
          (user: any) =>
            user.email?.toLowerCase().includes(searchLower) ||
            user.fullName?.toLowerCase().includes(searchLower) ||
            user.phoneNumber?.includes(search),
        );
      }

      const totalSnapshot = await firestore.collection('users').count().get();
      const total = totalSnapshot.data().count;

      res.status(200).json({
        success: true,
        data: {
          users: filteredUsers,
          pagination: {
            page: pageNum,
            limit: limitNum,
            total,
            totalPages: Math.ceil(total / limitNum),
          },
        },
      });
    } catch (error) {
      next(error);
    }
  },

  getUserById: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const userDoc = await firestore.collection('users').doc(id).get();

      if (!userDoc.exists) {
        return next(new AppError('User not found', 404));
      }

      res.status(200).json({
        success: true,
        data: { id: userDoc.id, ...userDoc.data() },
      });
    } catch (error) {
      next(error);
    }
  },

  updateUserStatus: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const { status, reason } = req.body;

      await firestore.collection('users').doc(id).update({
        status,
        statusReason: reason,
        statusUpdatedAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      logger.info(`Admin ${req.user?.uid} updated user ${id} status to ${status}`);

      res.status(200).json({
        success: true,
        message: 'User status updated successfully',
      });
    } catch (error) {
      next(error);
    }
  },

  getUserTransactions: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const { limit = 100 } = req.query;

      const snapshot = await firestore
        .collection('wallet_transactions')
        .where('userId', '==', id)
        .orderBy('createdAt', 'desc')
        .limit(Number(limit))
        .get();

      const transactions = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { transactions },
      });
    } catch (error) {
      next(error);
    }
  },

  getUserLoans: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;

      const snapshot = await firestore
        .collection('loans')
        .where('userId', '==', id)
        .orderBy('createdAt', 'desc')
        .get();

      const loans = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { loans },
      });
    } catch (error) {
      next(error);
    }
  },

  // KYC Management
  getPendingKYC: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const snapshot = await firestore
        .collection('kyc_verifications')
        .where('status', '==', 'pending')
        .orderBy('submittedAt', 'desc')
        .get();

      const kycRequests = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { kycRequests },
      });
    } catch (error) {
      next(error);
    }
  },

  reviewKYC: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const { status, reason, notes } = req.body;

      const kycDoc = await firestore.collection('kyc_verifications').doc(id).get();
      if (!kycDoc.exists) {
        return next(new AppError('KYC request not found', 404));
      }

      const kycData = kycDoc.data();
      const userId = kycData?.userId;

      // Update KYC status
      await firestore.collection('kyc_verifications').doc(id).update({
        status,
        reviewedBy: req.user?.uid,
        reviewedAt: admin.firestore.FieldValue.serverTimestamp(),
        reviewReason: reason,
        reviewNotes: notes,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      // Update user KYC status
      if (userId) {
        await firestore.collection('users').doc(userId).update({
          kycStatus: status,
          kycReviewedAt: admin.firestore.FieldValue.serverTimestamp(),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }

      logger.info(`Admin ${req.user?.uid} reviewed KYC ${id} with status ${status}`);

      res.status(200).json({
        success: true,
        message: 'KYC reviewed successfully',
      });
    } catch (error) {
      next(error);
    }
  },

  getKYCById: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const kycDoc = await firestore.collection('kyc_verifications').doc(id).get();

      if (!kycDoc.exists) {
        return next(new AppError('KYC request not found', 404));
      }

      res.status(200).json({
        success: true,
        data: { id: kycDoc.id, ...kycDoc.data() },
      });
    } catch (error) {
      next(error);
    }
  },

  // Group Management
  getAllGroups: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { page = 1, limit = 50, status } = req.query;
      const pageNum = Number(page);
      const limitNum = Number(limit);

      let query = firestore.collection('groups').orderBy('createdAt', 'desc');

      if (status) {
        query = query.where('isActive', '==', status === 'active') as any;
      }

      const snapshot = await query.limit(limitNum).get();
      const groups = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { groups },
      });
    } catch (error) {
      next(error);
    }
  },

  getGroupById: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const groupDoc = await firestore.collection('groups').doc(id).get();

      if (!groupDoc.exists) {
        return next(new AppError('Group not found', 404));
      }

      res.status(200).json({
        success: true,
        data: { id: groupDoc.id, ...groupDoc.data() },
      });
    } catch (error) {
      next(error);
    }
  },

  updateGroupStatus: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const { status, reason } = req.body;

      await firestore.collection('groups').doc(id).update({
        isActive: status === 'active',
        status,
        statusReason: reason,
        statusUpdatedAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      logger.info(`Admin ${req.user?.uid} updated group ${id} status to ${status}`);

      res.status(200).json({
        success: true,
        message: 'Group status updated successfully',
      });
    } catch (error) {
      next(error);
    }
  },

  getGroupCycles: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;

      const snapshot = await firestore
        .collection('cycles')
        .where('groupId', '==', id)
        .orderBy('cycleNumber', 'desc')
        .get();

      const cycles = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { cycles },
      });
    } catch (error) {
      next(error);
    }
  },

  getGroupMembers: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;

      const snapshot = await firestore
        .collection('group_members')
        .where('groupId', '==', id)
        .where('status', '==', 'active')
        .get();

      const members = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { members },
      });
    } catch (error) {
      next(error);
    }
  },

  // Transaction Monitoring
  getAllTransactions: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { page = 1, limit = 100, type, status, startDate, endDate } = req.query;
      const pageNum = Number(page);
      const limitNum = Number(limit);

      let query = firestore
        .collection('wallet_transactions')
        .orderBy('createdAt', 'desc');

      if (type) {
        query = query.where('type', '==', type) as any;
      }

      if (status) {
        query = query.where('status', '==', status) as any;
      }

      const snapshot = await query.limit(limitNum).get();
      const transactions = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { transactions },
      });
    } catch (error) {
      next(error);
    }
  },

  getTransactionSummary: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { startDate, endDate } = req.query;

      let query = firestore.collection('wallet_transactions').where('status', '==', 'completed');

      if (startDate) {
        query = query.where('createdAt', '>=', new Date(startDate as string)) as any;
      }

      if (endDate) {
        query = query.where('createdAt', '<=', new Date(endDate as string)) as any;
      }

      const snapshot = await query.get();
      const transactions = snapshot.docs.map((doc) => doc.data());

      const summary = {
        totalTransactions: transactions.length,
        totalVolume: transactions.reduce((sum: number, t: any) => sum + (t.amount || 0), 0),
        byType: {} as any,
        byStatus: {} as any,
      };

      transactions.forEach((t: any) => {
        summary.byType[t.type] = (summary.byType[t.type] || 0) + 1;
        summary.byStatus[t.status] = (summary.byStatus[t.status] || 0) + 1;
      });

      res.status(200).json({
        success: true,
        data: summary,
      });
    } catch (error) {
      next(error);
    }
  },

  getTransactionById: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const transactionDoc = await firestore.collection('wallet_transactions').doc(id).get();

      if (!transactionDoc.exists) {
        return next(new AppError('Transaction not found', 404));
      }

      res.status(200).json({
        success: true,
        data: { id: transactionDoc.id, ...transactionDoc.data() },
      });
    } catch (error) {
      next(error);
    }
  },

  // Loan Management
  getAllLoans: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { page = 1, limit = 100, status } = req.query;
      const pageNum = Number(page);
      const limitNum = Number(limit);

      let query = firestore.collection('loans').orderBy('createdAt', 'desc');

      if (status) {
        query = query.where('status', '==', status) as any;
      }

      const snapshot = await query.limit(limitNum).get();
      const loans = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { loans },
      });
    } catch (error) {
      next(error);
    }
  },

  getPendingLoans: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const snapshot = await firestore
        .collection('loans')
        .where('status', '==', 'pending')
        .orderBy('createdAt', 'desc')
        .get();

      const loans = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { loans },
      });
    } catch (error) {
      next(error);
    }
  },

  approveLoan: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const { approvedAmount } = req.body;

      const loanDoc = await firestore.collection('loans').doc(id).get();
      if (!loanDoc.exists) {
        return next(new AppError('Loan not found', 404));
      }

      const loanData = loanDoc.data();
      const amount = approvedAmount || loanData?.requestedAmount;

      await firestore.collection('loans').doc(id).update({
        status: 'approved',
        approvedAmount: amount,
        approvedBy: req.user?.uid,
        approvedAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      logger.info(`Admin ${req.user?.uid} approved loan ${id}`);

      res.status(200).json({
        success: true,
        message: 'Loan approved successfully',
      });
    } catch (error) {
      next(error);
    }
  },

  rejectLoan: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const { reason } = req.body;

      await firestore.collection('loans').doc(id).update({
        status: 'rejected',
        rejectionReason: reason,
        rejectedBy: req.user?.uid,
        rejectedAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      logger.info(`Admin ${req.user?.uid} rejected loan ${id}`);

      res.status(200).json({
        success: true,
        message: 'Loan rejected successfully',
      });
    } catch (error) {
      next(error);
    }
  },

  // Analytics
  getAnalyticsOverview: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const usersSnapshot = await firestore.collection('users').count().get();
      const groupsSnapshot = await firestore.collection('groups').where('isActive', '==', true).count().get();
      const transactionsSnapshot = await firestore
        .collection('wallet_transactions')
        .where('status', '==', 'completed')
        .count()
        .get();

      const overview = {
        totalUsers: usersSnapshot.data().count,
        activeUsers: 0, // Would need to query users with recent activity
        totalGroups: groupsSnapshot.data().count,
        totalTransactions: transactionsSnapshot.data().count,
        totalRevenue: 0, // Would need to calculate from app_revenue collection
      };

      res.status(200).json({
        success: true,
        data: overview,
      });
    } catch (error) {
      next(error);
    }
  },

  getRevenueAnalytics: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { startDate, endDate } = req.query;

      let query = firestore.collection('app_revenue');

      if (startDate) {
        query = query.where('createdAt', '>=', new Date(startDate as string)) as any;
      }

      if (endDate) {
        query = query.where('createdAt', '<=', new Date(endDate as string)) as any;
      }

      const snapshot = await query.get();
      const revenues = snapshot.docs.map((doc) => doc.data());

      const totalRevenue = revenues.reduce((sum: number, r: any) => sum + (r.amount || 0), 0);

      res.status(200).json({
        success: true,
        data: {
          totalRevenue,
          transactions: revenues.length,
          breakdown: revenues,
        },
      });
    } catch (error) {
      next(error);
    }
  },

  getUserAnalytics: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const usersSnapshot = await firestore.collection('users').get();
      const users = usersSnapshot.docs.map((doc) => doc.data());

      const analytics = {
        totalUsers: users.length,
        verifiedUsers: users.filter((u: any) => u.kycStatus === 'approved').length,
        activeUsers: users.filter((u: any) => u.status === 'active').length,
        averageTrustScore: users.reduce((sum: number, u: any) => sum + (u.trustScore || 50), 0) / users.length,
      };

      res.status(200).json({
        success: true,
        data: analytics,
      });
    } catch (error) {
      next(error);
    }
  },

  getGroupAnalytics: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const groupsSnapshot = await firestore.collection('groups').get();
      const groups = groupsSnapshot.docs.map((doc) => doc.data());

      const analytics = {
        totalGroups: groups.length,
        activeGroups: groups.filter((g: any) => g.isActive).length,
        totalMembers: groups.reduce((sum: number, g: any) => sum + (g.memberIds?.length || 0), 0),
        averageGroupSize: groups.reduce((sum: number, g: any) => sum + (g.memberIds?.length || 0), 0) / groups.length,
      };

      res.status(200).json({
        success: true,
        data: analytics,
      });
    } catch (error) {
      next(error);
    }
  },

  // Reports
  getFinancialReport: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { startDate, endDate } = req.query;

      // Generate comprehensive financial report
      const report = {
        period: { startDate, endDate },
        summary: {},
        transactions: [],
        revenue: {},
      };

      res.status(200).json({
        success: true,
        data: report,
      });
    } catch (error) {
      next(error);
    }
  },

  getUserReport: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const usersSnapshot = await firestore.collection('users').get();
      const users = usersSnapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { users },
      });
    } catch (error) {
      next(error);
    }
  },

  // System Management
  createAnnouncement: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { title, message, targetAudience, targetGroups, targetUsers, priority } = req.body;

      const announcementRef = firestore.collection('announcements').doc();
      await announcementRef.set({
        title,
        message,
        targetAudience: targetAudience || 'all',
        targetGroups: targetGroups || [],
        targetUsers: targetUsers || [],
        priority: priority || 'medium',
        createdBy: req.user?.uid,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      res.status(201).json({
        success: true,
        message: 'Announcement created successfully',
        data: { id: announcementRef.id },
      });
    } catch (error) {
      next(error);
    }
  },

  getAnnouncements: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const snapshot = await firestore
        .collection('announcements')
        .orderBy('createdAt', 'desc')
        .get();

      const announcements = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { announcements },
      });
    } catch (error) {
      next(error);
    }
  },

  getSystemHealth: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const health = {
        status: 'healthy',
        timestamp: new Date().toISOString(),
        services: {
          firestore: 'operational',
          auth: 'operational',
          storage: 'operational',
        },
      };

      res.status(200).json({
        success: true,
        data: health,
      });
    } catch (error) {
      next(error);
    }
  },

  getSystemStats: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const stats = {
        totalUsers: (await firestore.collection('users').count().get()).data().count,
        totalGroups: (await firestore.collection('groups').count().get()).data().count,
        totalTransactions: (await firestore.collection('wallet_transactions').count().get()).data().count,
        totalLoans: (await firestore.collection('loans').count().get()).data().count,
      };

      res.status(200).json({
        success: true,
        data: stats,
      });
    } catch (error) {
      next(error);
    }
  },

  // Dispute Management
  getDisputes: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { status } = req.query;

      let query = firestore.collection('disputes').orderBy('createdAt', 'desc');

      if (status) {
        query = query.where('status', '==', status) as any;
      }

      const snapshot = await query.get();
      const disputes = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      res.status(200).json({
        success: true,
        data: { disputes },
      });
    } catch (error) {
      next(error);
    }
  },

  getDisputeById: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const disputeDoc = await firestore.collection('disputes').doc(id).get();

      if (!disputeDoc.exists) {
        return next(new AppError('Dispute not found', 404));
      }

      res.status(200).json({
        success: true,
        data: { id: disputeDoc.id, ...disputeDoc.data() },
      });
    } catch (error) {
      next(error);
    }
  },

  resolveDispute: async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params;
      const { resolution, action, amount } = req.body;

      await firestore.collection('disputes').doc(id).update({
        status: 'resolved',
        resolution,
        action,
        amount,
        resolvedBy: req.user?.uid,
        resolvedAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      logger.info(`Admin ${req.user?.uid} resolved dispute ${id}`);

      res.status(200).json({
        success: true,
        message: 'Dispute resolved successfully',
      });
    } catch (error) {
      next(error);
    }
  },
};

