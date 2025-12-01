import { Router } from 'express';
import { authenticate } from '../middleware/authenticate';
import { requireAdmin } from '../middleware/adminAuth';
import { adminIPWhitelist } from '../middleware/ipWhitelist.middleware';
import { validateRequest } from '../middleware/validateRequest';
import { adminController } from '../controllers/admin.controller';
import {
  updateUserStatusSchema,
  reviewKYCSchema,
  updateGroupStatusSchema,
  createAnnouncementSchema,
} from '../schemas/admin.schema';

export const adminRoutes = Router();

// All admin routes require authentication and admin role
adminRoutes.use(authenticate);
adminRoutes.use(requireAdmin);
adminRoutes.use(adminIPWhitelist); // IP whitelist for admin routes

// User Management
adminRoutes.get('/users', adminController.getAllUsers);
adminRoutes.get('/users/:id', adminController.getUserById);
adminRoutes.put('/users/:id/status', validateRequest(updateUserStatusSchema), adminController.updateUserStatus);
adminRoutes.get('/users/:id/transactions', adminController.getUserTransactions);
adminRoutes.get('/users/:id/loans', adminController.getUserLoans);

// KYC Management
adminRoutes.get('/kyc/pending', adminController.getPendingKYC);
adminRoutes.post('/kyc/:id/review', validateRequest(reviewKYCSchema), adminController.reviewKYC);
adminRoutes.get('/kyc/:id', adminController.getKYCById);

// Group Management
adminRoutes.get('/groups', adminController.getAllGroups);
adminRoutes.get('/groups/:id', adminController.getGroupById);
adminRoutes.put('/groups/:id/status', validateRequest(updateGroupStatusSchema), adminController.updateGroupStatus);
adminRoutes.get('/groups/:id/cycles', adminController.getGroupCycles);
adminRoutes.get('/groups/:id/members', adminController.getGroupMembers);

// Transaction Monitoring
adminRoutes.get('/transactions', adminController.getAllTransactions);
adminRoutes.get('/transactions/summary', adminController.getTransactionSummary);
adminRoutes.get('/transactions/:id', adminController.getTransactionById);

// Loan Management
adminRoutes.get('/loans', adminController.getAllLoans);
adminRoutes.get('/loans/pending', adminController.getPendingLoans);
adminRoutes.post('/loans/:id/approve', adminController.approveLoan);
adminRoutes.post('/loans/:id/reject', adminController.rejectLoan);

// Analytics & Reports
adminRoutes.get('/analytics/overview', adminController.getAnalyticsOverview);
adminRoutes.get('/analytics/revenue', adminController.getRevenueAnalytics);
adminRoutes.get('/analytics/users', adminController.getUserAnalytics);
adminRoutes.get('/analytics/groups', adminController.getGroupAnalytics);
adminRoutes.get('/reports/financial', adminController.getFinancialReport);
adminRoutes.get('/reports/users', adminController.getUserReport);

// System Management
adminRoutes.post('/announcements', validateRequest(createAnnouncementSchema), adminController.createAnnouncement);
adminRoutes.get('/announcements', adminController.getAnnouncements);
adminRoutes.get('/system/health', adminController.getSystemHealth);
adminRoutes.get('/system/stats', adminController.getSystemStats);

// Dispute Management
adminRoutes.get('/disputes', adminController.getDisputes);
adminRoutes.get('/disputes/:id', adminController.getDisputeById);
adminRoutes.post('/disputes/:id/resolve', adminController.resolveDispute);

