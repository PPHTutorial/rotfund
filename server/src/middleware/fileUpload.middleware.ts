import { Request, Response, NextFunction } from 'express';
import { logger } from '../utils/logger';
import multer from 'multer';
import path from 'path';

/**
 * File Upload Validation Middleware
 * Validates file type, size, and content for KYC uploads
 */

// Allowed file types
const ALLOWED_MIME_TYPES = [
  'image/jpeg',
  'image/jpg',
  'image/png',
  'application/pdf',
];

const MAX_FILE_SIZE = 5 * 1024 * 1024; // 5MB
const MAX_FILES = 3;

// Configure multer storage
const storage = multer.memoryStorage();

// File filter
const fileFilter = (
  req: Request,
  file: Express.Multer.File,
  cb: multer.FileFilterCallback,
) => {
  if (ALLOWED_MIME_TYPES.includes(file.mimetype)) {
    cb(null, true);
  } else {
    logger.warn('Invalid file type uploaded', {
      mimetype: file.mimetype,
      originalname: file.originalname,
      ip: req.ip,
    });
    cb(new Error('Invalid file type. Only JPEG, PNG, and PDF are allowed.'));
  }
};

// Multer instance
export const upload = multer({
  storage,
  fileFilter,
  limits: {
    fileSize: MAX_FILE_SIZE,
    files: MAX_FILES,
  },
});

/**
 * Validate uploaded files
 */
export const validateUploadedFiles = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  if (!req.files || (Array.isArray(req.files) && req.files.length === 0)) {
    return next();
  }

  const files = Array.isArray(req.files) ? req.files : [req.files];

  // Check file count
  if (files.length > MAX_FILES) {
    logger.warn('Too many files uploaded', {
      count: files.length,
      max: MAX_FILES,
      ip: req.ip,
    });
    return res.status(400).json({
      success: false,
      message: `Maximum ${MAX_FILES} files allowed`,
    });
  }

  // Validate each file
  for (const file of files) {
    // Check file size
    if (file.size > MAX_FILE_SIZE) {
      logger.warn('File too large', {
        filename: file.originalname,
        size: file.size,
        max: MAX_FILE_SIZE,
        ip: req.ip,
      });
      return res.status(400).json({
        success: false,
        message: `File ${file.originalname} exceeds maximum size of 5MB`,
      });
    }

    // Check file extension
    const ext = path.extname(file.originalname).toLowerCase();
    const allowedExts = ['.jpg', '.jpeg', '.png', '.pdf'];
    if (!allowedExts.includes(ext)) {
      logger.warn('Invalid file extension', {
        filename: file.originalname,
        extension: ext,
        ip: req.ip,
      });
      return res.status(400).json({
        success: false,
        message: `Invalid file extension for ${file.originalname}`,
      });
    }

    // Additional validation: Check file signature (magic bytes)
    // This prevents file type spoofing
    const buffer = file.buffer;
    if (buffer.length < 4) {
      return res.status(400).json({
        success: false,
        message: 'Invalid file',
      });
    }

    // JPEG: FF D8 FF
    // PNG: 89 50 4E 47
    // PDF: 25 50 44 46
    const isValidFile = 
      (buffer[0] === 0xFF && buffer[1] === 0xD8 && buffer[2] === 0xFF) || // JPEG
      (buffer[0] === 0x89 && buffer[1] === 0x50 && buffer[2] === 0x4E && buffer[3] === 0x47) || // PNG
      (buffer[0] === 0x25 && buffer[1] === 0x50 && buffer[2] === 0x44 && buffer[3] === 0x46); // PDF

    if (!isValidFile) {
      logger.warn('File signature mismatch', {
        filename: file.originalname,
        mimetype: file.mimetype,
        ip: req.ip,
      });
      return res.status(400).json({
        success: false,
        message: 'File type does not match file content',
      });
    }
  }

  next();
};

