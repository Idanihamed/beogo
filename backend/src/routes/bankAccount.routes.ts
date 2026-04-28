import { Router } from 'express';
import { authenticate } from '../middlewares/authMiddleware';
import { addBankAccount, getBankAccounts, deleteBankAccount } from '../controllers/bankAccount.controller';

const router = Router();

router.post('/', authenticate, addBankAccount);
router.get('/', authenticate, getBankAccounts);
router.delete('/:id', authenticate, deleteBankAccount);

export default router;
