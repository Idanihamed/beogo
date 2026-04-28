import { Request, Response } from 'express';
import { PrismaClient } from '@prisma/client';
import { AuthRequest } from '../middlewares/authMiddleware';

const prisma = new PrismaClient();

export const createSavingsGoal = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const { title, targetAmount, category, deadline, isAutoSave, autoSaveAmount, autoSaveFrequency } = req.body;

    const savingsGoal = await prisma.savingsGoal.create({
      data: {
        userId,
        title,
        targetAmount: parseFloat(targetAmount),
        category,
        deadline: deadline ? new Date(deadline) : null,
        isAutoSave: isAutoSave || false,
        autoSaveAmount: autoSaveAmount ? parseFloat(autoSaveAmount) : null,
        autoSaveFrequency,
        status: 'active',
      },
    });

    res.status(201).json({ message: 'Savings goal created successfully', savingsGoal });
  } catch (error) {
    console.error('Create savings goal error:', error);
    res.status(500).json({ error: 'Failed to create savings goal' });
  }
};

export const getSavingsGoals = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const savingsGoals = await prisma.savingsGoal.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
    });

    res.json({ savingsGoals });
  } catch (error) {
    console.error('Get savings goals error:', error);
    res.status(500).json({ error: 'Failed to retrieve savings goals' });
  }
};

export const updateSavingsGoal = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    const id = req.params.id as string;
    const { currentAmount, status } = req.body;

    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const savingsGoal = await prisma.savingsGoal.findUnique({
      where: { id },
    });

    if (!savingsGoal || savingsGoal.userId !== userId) {
      res.status(404).json({ error: 'Savings goal not found' });
      return;
    }

    const updatedGoal = await prisma.savingsGoal.update({
      where: { id },
      data: {
        currentAmount: currentAmount !== undefined ? parseFloat(currentAmount) : undefined,
        status: status !== undefined ? status : undefined,
      },
    });

    res.json({ message: 'Savings goal updated successfully', savingsGoal: updatedGoal });
  } catch (error) {
    console.error('Update savings goal error:', error);
    res.status(500).json({ error: 'Failed to update savings goal' });
  }
};
