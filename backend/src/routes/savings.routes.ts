import { Router } from 'express';
import { authenticate } from '../middlewares/authMiddleware';
import { createSavingsGoal, getSavingsGoals, updateSavingsGoal } from '../controllers/savings.controller';

const router = Router();

router.post('/', authenticate, createSavingsGoal);
router.get('/', authenticate, getSavingsGoals);
router.patch('/:id', authenticate, updateSavingsGoal);

export default router;
