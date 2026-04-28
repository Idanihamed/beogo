import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import dotenv from 'dotenv';
import { PrismaClient } from '@prisma/client';

dotenv.config();

const app = express();
const prisma = new PrismaClient();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(helmet());
app.use(express.json());

app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'Beogo Backend is running!' });
});

import authRoutes from './routes/auth.routes';
import transactionRoutes from './routes/transaction.routes';
import bankAccountRoutes from './routes/bankAccount.routes';
import bankCardRoutes from './routes/bankCard.routes';
import savingsRoutes from './routes/savings.routes';
import safelockRoutes from './routes/safelock.routes';
import investmentRoutes from './routes/investment.routes';
import notificationRoutes from './routes/notification.routes';

app.use('/api/auth', authRoutes);
app.use('/api/transactions', transactionRoutes);
app.use('/api/bank-accounts', bankAccountRoutes);
app.use('/api/cards', bankCardRoutes);
app.use('/api/savings', savingsRoutes);
app.use('/api/safelocks', safelockRoutes);
app.use('/api/investments', investmentRoutes);
app.use('/api/notifications', notificationRoutes);

app.listen(Number(PORT), '0.0.0.0', () => {
  console.log(`Server is running on http://192.168.100.107:${PORT}`);
});
