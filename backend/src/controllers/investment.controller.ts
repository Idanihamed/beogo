import { Response } from 'express';
import { PrismaClient } from '@prisma/client';
import { AuthRequest } from '../middlewares/authMiddleware';

const prisma = new PrismaClient();

export const getInvestmentProjects = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const projects = await prisma.investmentProject.findMany({
      where: { status: 'funding' },
      orderBy: { createdAt: 'desc' },
    });
    res.json({ projects });
  } catch (error) {
    console.error('Get investment projects error:', error);
    res.status(500).json({ error: 'Failed to retrieve investment projects' });
  }
};

export const getInvestmentProjectById = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const id = req.params.id as string;
    const project = await prisma.investmentProject.findUnique({
      where: { id },
    });

    if (!project) {
      res.status(404).json({ error: 'Project not found' });
      return;
    }

    res.json({ project });
  } catch (error) {
    console.error('Get project error:', error);
    res.status(500).json({ error: 'Failed to retrieve project details' });
  }
};

export const createInvestment = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const { projectId, amount } = req.body;
    const investmentAmount = parseFloat(amount);

    const project = await prisma.investmentProject.findUnique({
      where: { id: projectId },
    });

    if (!project || project.status !== 'funding') {
      res.status(400).json({ error: 'Project not available for investment' });
      return;
    }

    if (investmentAmount < project.minInvestment || investmentAmount > project.maxInvestment) {
      res.status(400).json({ error: `Investment must be between ${project.minInvestment} and ${project.maxInvestment}` });
      return;
    }

    const returnDate = new Date();
    returnDate.setMonth(returnDate.getMonth() + project.durationMonths);

    const expectedReturn = investmentAmount * (1 + project.expectedReturn / 100);

    // Use a transaction to create investment and update project raisedAmount
    const [investment] = await prisma.$transaction([
      prisma.investment.create({
        data: {
          userId,
          projectId,
          amount: investmentAmount,
          expectedReturn,
          returnDate,
          status: 'active',
        },
      }),
      prisma.investmentProject.update({
        where: { id: projectId },
        data: {
          raisedAmount: { increment: investmentAmount },
        },
      }),
    ]);

    res.status(201).json({ message: 'Investment successful', investment });
  } catch (error) {
    console.error('Create investment error:', error);
    res.status(500).json({ error: 'Failed to process investment' });
  }
};

export const getUserInvestments = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      res.status(401).json({ error: 'Unauthorized' });
      return;
    }

    const investments = await prisma.investment.findMany({
      where: { userId },
      include: { project: true },
      orderBy: { createdAt: 'desc' },
    });

    res.json({ investments });
  } catch (error) {
    console.error('Get user investments error:', error);
    res.status(500).json({ error: 'Failed to retrieve investments' });
  }
};
