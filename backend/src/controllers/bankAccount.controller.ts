import { Request, Response } from 'express';
import { PrismaClient } from '@prisma/client';
import { AuthRequest } from '../middlewares/authMiddleware';

const prisma = new PrismaClient();

export const addBankAccount = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const { bankName, accountName, accountNumber, maskedAccountNumber, bankLogo, isDefault } = req.body;

    const bankAccount = await prisma.bankAccount.create({
      data: {
        userId,
        bankName,
        accountName,
        accountNumber,
        maskedAccountNumber,
        bankLogo,
        isDefault: isDefault || false,
        isVerified: true, // Auto verify for now
      },
    });

    res.status(201).json({ message: 'Bank account added successfully', bankAccount });
  } catch (error) {
    console.error('Add bank account error:', error);
    res.status(500).json({ error: 'Failed to add bank account' });
  }
};

export const getBankAccounts = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const bankAccounts = await prisma.bankAccount.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
    });

    res.json({ bankAccounts });
  } catch (error) {
    console.error('Get bank accounts error:', error);
    res.status(500).json({ error: 'Failed to retrieve bank accounts' });
  }
};

export const deleteBankAccount = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    const id = req.params.id as string;

    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const bankAccount = await prisma.bankAccount.findUnique({
      where: { id },
    });

    if (!bankAccount || bankAccount.userId !== userId) {
      res.status(404).json({ error: 'Bank account not found' });
      return;
    }

    await prisma.bankAccount.delete({
      where: { id },
    });

    res.json({ message: 'Bank account deleted successfully' });
  } catch (error) {
    console.error('Delete bank account error:', error);
    res.status(500).json({ error: 'Failed to delete bank account' });
  }
};
