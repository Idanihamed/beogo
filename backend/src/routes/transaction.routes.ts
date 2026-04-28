import { Router } from 'express';
import { getTransactions, createDeposit, createWithdrawal } from '../controllers/transaction.controller';
import { authenticate } from '../middlewares/authMiddleware';

const router = Router();

// Protect all transaction routes
router.use(authenticate);

router.get('/', getTransactions);
router.post('/deposit', createDeposit);
router.post('/withdraw', createWithdrawal);

export default router;
