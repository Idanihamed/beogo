import { Router } from 'express';
import { authenticate } from '../middlewares/authMiddleware';
import { 
  getInvestmentProjects, 
  getInvestmentProjectById, 
  createInvestment, 
  getUserInvestments 
} from '../controllers/investment.controller';

const router = Router();

router.get('/projects', authenticate, getInvestmentProjects);
router.get('/projects/:id', authenticate, getInvestmentProjectById);
router.post('/', authenticate, createInvestment);
router.get('/', authenticate, getUserInvestments);

export default router;
