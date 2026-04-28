import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Seeding database...');

  // 1. Initial Investment Projects
  const projects = [
    {
      title: 'Élevage de Bovins - Ferme de Loumbila',
      description: 'Investissez dans l\'engraissement de bœufs pour le marché local et l\'exportation. Rendement attractif sur 6 mois.',
      category: 'agriculture',
      targetAmount: 5000000,
      raisedAmount: 1250000,
      expectedReturn: 12.5,
      durationMonths: 6,
      riskLevel: 'Faible',
      minInvestment: 50000,
      maxInvestment: 1000000,
      imageUrl: 'https://images.unsplash.com/photo-1547496502-affa22d38842?q=80&w=1000&auto=format&fit=crop',
    },
    {
      title: 'Production de Maïs Hybride - Bobo',
      description: 'Soutenez la production mécanisée de maïs sur 50 hectares. Utilisation de semences à haut rendement.',
      category: 'agriculture',
      targetAmount: 10000000,
      raisedAmount: 4500000,
      expectedReturn: 15.0,
      durationMonths: 5,
      riskLevel: 'Moyen',
      minInvestment: 25000,
      maxInvestment: 2000000,
      imageUrl: 'https://images.unsplash.com/photo-1551373884-8a0750074df7?q=80&w=1000&auto=format&fit=crop',
    },
    {
      title: 'Logements Écologiques - Ouaga 2000',
      description: 'Promotion immobilière de villas bioclimatiques en briques de terre compressée (BTC).',
      category: 'real_estate',
      targetAmount: 50000000,
      raisedAmount: 15000000,
      expectedReturn: 18.0,
      durationMonths: 18,
      riskLevel: 'Moyen',
      minInvestment: 500000,
      maxInvestment: 10000000,
      imageUrl: 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?q=80&w=1000&auto=format&fit=crop',
    },
    {
      title: 'Centrale Solaire Villageoise',
      description: 'Installation de kits solaires pour l\'électrification d\'un village de 500 habitants.',
      category: 'energie',
      targetAmount: 3000000,
      raisedAmount: 2800000,
      expectedReturn: 10.0,
      durationMonths: 12,
      riskLevel: 'Très Faible',
      minInvestment: 10000,
      maxInvestment: 500000,
      imageUrl: 'https://images.unsplash.com/photo-1509391366360-fe5bb6521e7.jpg',
    }
  ];

  for (const project of projects) {
    await prisma.investmentProject.upsert({
      where: { id: `project-${project.category}-${project.durationMonths}` }, // Using a stable ID for seeding
      update: project,
      create: {
        ...project,
        id: `project-${project.category}-${project.durationMonths}`
      },
    });
  }

  console.log('✅ Seeding completed.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
