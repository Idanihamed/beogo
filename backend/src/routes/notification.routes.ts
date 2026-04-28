import { Router } from 'express';
import { authenticate } from '../middlewares/authMiddleware';
import { 
  getNotifications, 
  markAsRead, 
  markAllAsRead 
} from '../controllers/notification.controller';

const router = Router();

router.get('/', authenticate, getNotifications);
router.patch('/:id/read', authenticate, markAsRead);
router.post('/read-all', authenticate, markAllAsRead);

export default router;
