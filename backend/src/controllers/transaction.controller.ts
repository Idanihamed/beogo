import { Request, Response } from 'express';
import { prisma } from '../utils/db';

export const getTransactions = async (req: Request, res: Response): Promise<void> => {
  try {
    const userId = (req as any).user.id;

    const transactions = await prisma.transaction.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });

    res.status(200).json({ transactions });
  } catch (error) {
    console.error('Get transactions error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
};

export const createDeposit = async (req: Request, res: Response): Promise<void> => {
  try {
    const userId = (req as any).user.id;
    const { amount, paymentMethod, reference } = req.body;

    if (!amount || amount <= 0) {
      res.status(400).json({ error: 'Invalid amount' });
      return;
    }

    // Use transaction to ensure data integrity
    const result = await prisma.$transaction(async (tx) => {
      // 1. Create transaction record
      const transaction = await tx.transaction.create({
        data: {
          userId,
          type: 'deposit',
          amount,
          status: 'completed',
          paymentMethod,
          reference: reference || `DEP-${Date.now()}`,
          description: `Dépôt via ${paymentMethod}`,
          category: 'deposit',
        },
      });

      // 2. Update user account balance
      const account = await tx.account.update({
        where: { userId },
        data: {
          availableBalance: { increment: amount },
          totalBalance: { increment: amount },
        },
      });

      return { transaction, account };
    });

    res.status(201).json(result);
  } catch (error) {
    console.error('Create deposit error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
};

export const createWithdrawal = async (req: Request, res: Response): Promise<void> => {
  try {
    const userId = (req as any).user.id;
    const { amount, paymentMethod, reference } = req.body;

    if (!amount || amount <= 0) {
      res.status(400).json({ error: 'Invalid amount' });
      return;
    }

    const result = await prisma.$transaction(async (tx) => {
      // 1. Check balance
      const account = await tx.account.findUnique({
        where: { userId },
      });

      if (!account || account.availableBalance < amount) {
        throw new Error('Insufficient funds');
      }

      // 2. Create transaction record
      const transaction = await tx.transaction.create({
        data: {
          userId,
          type: 'withdrawal',
          amount,
          status: 'completed',
          paymentMethod,
          reference: reference || `WDL-${Date.now()}`,
          description: `Retrait via ${paymentMethod}`,
          category: 'withdrawal',
        },
      });

      // 3. Update balance
      const updatedAccount = await tx.account.update({
        where: { userId },
        data: {
          availableBalance: { decrement: amount },
          totalBalance: { decrement: amount },
        },
      });

      return { transaction, account: updatedAccount };
    });

    res.status(201).json(result);
  } catch (error: any) {
    console.error('Create withdrawal error:', error);
    if (error.message === 'Insufficient funds') {
      res.status(400).json({ error: error.message });
      return;
    }
    res.status(500).json({ error: 'Internal server error' });
  }
};
