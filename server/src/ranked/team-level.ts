import type { Prisma } from '../generated/prisma/client.js';

type RawClient = Pick<Prisma.TransactionClient, '$executeRaw'>;

/**
 * Refaz a soma dos níveis do time de batalha, que a busca usa (competitive/01, RF-11):
 * nula sem os 3. Todo caminho que muda o nível de um Ecobeast ou apaga um põe isto na
 * transação dele, depois da escrita; é uma consulta só, que cabe nas transações em lista.
 */
export function refreshTeamLevelSum(tx: RawClient, playerId: string) {
  return tx.$executeRaw`
    UPDATE "ecobeasts"."ranked_profiles" AS profile
    SET "team_level_sum" = (
      SELECT CASE WHEN count(*) = 3 THEN sum(creature."level")::int END
      FROM "ecobeasts"."ranked_team_slots" AS slot
      JOIN "ecobeasts"."creature_instances" AS creature
        ON creature."uid" = slot."creature_uid"
      WHERE slot."player_id" = profile."player_id"
    )
    WHERE profile."player_id" = ${playerId}::uuid`;
}
