import { Request, Response } from 'express';
import { PrismaClient } from '@prisma/client';
import { AuthRequest } from '../middlewares/authMiddleware';

const prisma = new PrismaClient();

export const createSafelock = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const { title, amount, durationDays } = req.body;

    const startDate = new Date();
    const endDate = new Date(startDate);
    endDate.setDate(endDate.getDate() + (parseInt(durationDays) || 30));

    // Calculate interest rate based on duration (example logic)
    const interestRate = durationDays >= 365 ? 12 : durationDays >= 180 ? 8 : durationDays >= 90 ? 5 : 2;

    const safelock = await prisma.safelock.create({
      data: {
        userId,
        title,
        amount: parseFloat(amount),
        interestRate,
        startDate,
        endDate,
        status: 'locked',
      },
    });

    res.status(201).json({ message: 'Safelock created successfully', safelock });
  } catch (error) {
    console.error('Create safelock error:', error);
    res.status(500).json({ error: 'Failed to create safelock' });
  }
};

export const getSafelocks = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const safelocks = await prisma.safelock.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
    });

    res.json({ safelocks });
  } catch (error) {
    console.error('Get safelocks error:', error);
    res.status(500).json({ error: 'Failed to retrieve safelocks' });
  }
};
