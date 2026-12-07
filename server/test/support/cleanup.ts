import { createTestPrisma } from './db.js';

export default async function cleanupTestPlayers(): Promise<void> {
  const prisma = createTestPrisma();
  try {
    // A margem de 1 h protege uma suíte que esteja rodando ao mesmo tempo, em outra sessão.
    const removed = await prisma.$executeRaw`
      DELETE FROM ecobeasts.players p
      WHERE p.created_at < now() - interval '1 hour'
        AND NOT EXISTS (SELECT 1 FROM auth.users u WHERE u.id = p.id)`;
    if (removed > 0) console.log(`e2e: ${removed} jogador(es) de teste esquecido(s) apagado(s)`);
  } finally {
    await prisma.$disconnect();
  }
}
