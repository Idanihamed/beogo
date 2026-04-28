import { Router } from 'express';
import { authenticate } from '../middlewares/authMiddleware';
import { issueCard, getCards, updateCardStatus } from '../controllers/bankCard.controller';

const router = Router();

router.post('/', authenticate, issueCard);
router.get('/', authenticate, getCards);
router.patch('/:id', authenticate, updateCardStatus);

export default router;
