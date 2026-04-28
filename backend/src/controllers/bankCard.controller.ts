import { Request, Response } from 'express';
import { PrismaClient } from '@prisma/client';
import { AuthRequest } from '../middlewares/authMiddleware';

const prisma = new PrismaClient();

export const issueCard = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const { type, network, cardHolderName } = req.body;

    // Generate random mock card details
    const cardNumber = `4000${Math.floor(100000000000 + Math.random() * 900000000000)}`;
    const maskedNumber = `**** **** **** ${cardNumber.slice(-4)}`;
    const cvv = `${Math.floor(100 + Math.random() * 900)}`;
    
    // Default expiry 3 years from now
    const expiryDateObj = new Date();
    expiryDateObj.setFullYear(expiryDateObj.getFullYear() + 3);
    const expiryDate = `${(expiryDateObj.getMonth() + 1).toString().padStart(2, '0')}/${expiryDateObj.getFullYear().toString().slice(-2)}`;

    const card = await prisma.bankCard.create({
      data: {
        userId,
        cardNumber,
        maskedNumber,
        cardHolderName: cardHolderName || 'User Name',
        expiryDate,
        cvv,
        network: network || 'visa',
        type: type || 'virtual',
        isActive: true,
        balance: 0,
        monthlyLimit: 1000000,
      },
    });

    res.status(201).json({ message: 'Card issued successfully', card });
  } catch (error) {
    console.error('Issue card error:', error);
    res.status(500).json({ error: 'Failed to issue card' });
  }
};

export const getCards = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const cards = await prisma.bankCard.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
    });

    res.json({ cards });
  } catch (error) {
    console.error('Get cards error:', error);
    res.status(500).json({ error: 'Failed to retrieve cards' });
  }
};

export const updateCardStatus = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    const id = req.params.id as string;
    const { isActive, monthlyLimit } = req.body;

    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const card = await prisma.bankCard.findUnique({
      where: { id },
    });

    if (!card || card.userId !== userId) {
      res.status(404).json({ error: 'Card not found' });
      return;
    }

    const updatedCard = await prisma.bankCard.update({
      where: { id },
      data: {
        isActive: isActive !== undefined ? isActive : card.isActive,
        monthlyLimit: monthlyLimit !== undefined ? monthlyLimit : card.monthlyLimit,
      },
    });

    res.json({ message: 'Card updated successfully', card: updatedCard });
  } catch (error) {
    console.error('Update card error:', error);
    res.status(500).json({ error: 'Failed to update card' });
  }
};
