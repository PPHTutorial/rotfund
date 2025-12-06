import { Router } from 'express';
import { rateLimiter } from '../middleware/rateLimiter';
import { geolocationController } from '../controllers/geolocation.controller';

export const geolocationRoutes = Router();

// Get user location data
geolocationRoutes.get(
  '/location',
  rateLimiter,
  geolocationController.getLocation,
);

