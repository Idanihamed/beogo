import { Router } from 'express';
import { authenticate } from '../middlewares/authMiddleware';
import { createSafelock, getSafelocks } from '../controllers/safelock.controller';

const router = Router();

router.post('/', authenticate, createSafelock);
router.get('/', authenticate, getSafelocks);

export default router;
