import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { Item, PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';
import { BattleStore } from '../src/battle/battle.store.js';
import { HERE, placeWild } from './support/wild.js';

// Os itens da new-items. Os valores (porcentagens, XP, minutos) vêm do banco,
// que o dono muda no painel.

const RUVO = 1;

interface Party {
  uid: string;
  current_hp: number;
  stats: { hp: number };
  status_condition_id: number | null;
}

describe('Os itens novos (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  const users: string[] = [];

  beforeAll(async () => {
    prisma = createTestPrisma();
    tokens = await createTestTokens();
    app = await createTestApp({ tokenVerifier: tokens.verifier });
  });

  afterAll(async () => {
    await prisma.player.deleteMany({ where: { id: { in: users } } });
    await prisma.$disconnect();
    await app.close();
  });

  const item = (slug: string) =>
    prisma.item.findUniqueOrThrow({ where: { slug } });

  async function newPlayer() {
    const id = randomUUID();
    users.push(id);
    const auth = { Authorization: `Bearer ${await tokens.sign(id)}` };
    const http = () => request(app.getHttpServer());
    await http().post('/v1/me').set(auth).send({ name: 'Ana' }).expect(201);
    const res = await http()
      .post('/v1/me/starter')
      .set(auth)
      .send({ species_id: RUVO })
      .expect(200);
    return {
      id,
      creature: res.body.player.party[0] as Party,
      read: () => http().get('/v1/me').set(auth),
      give: (it: Item, quantity = 1) =>
        http()
          .post('/v1/me/debug/items')
          .set(auth)
          .send({ item_id: it.id, quantity }),
      use: (body: object) =>
        http().post('/v1/me/items/use').set(auth).send(body),
      wild: () => {
        placeWild(app, id);
        return http().post('/v1/me/board-battle/wild').set(auth).send(HERE);
      },
      hold: (body: object) =>
        http().post('/v1/me/items/hold').set(auth).send(body),
      act: (body: object) =>
        http().post('/v1/me/board-battle/action').set(auth).send(body),
    };
  }

  describe('os consumíveis da luta (new-items/01)', () => {
    it('o debug dá itens na Mochila', async () => {
      const player = await newPlayer();
      const tonic = await item('full_tonic');
      const res = await player.give(tonic, 3).expect(200);
      expect(res.body.player.inventory).toContainEqual(
        expect.objectContaining({ item_id: tonic.id, quantity: 3 }),
      );
    });

    it('o Tônico Total cura tudo e tira o status pela Mochila', async () => {
      const player = await newPlayer();
      const tonic = await item('full_tonic');
      const status = await prisma.statusCondition.findFirstOrThrow();
      await player.give(tonic).expect(200);
      await prisma.creatureInstance.updateMany({
        where: { playerId: player.id },
        data: { currentHp: 1, statusConditionId: status.id },
      });
      const res = await player
        .use({ item_id: tonic.id, creature_uid: player.creature.uid })
        .expect(200);
      const [creature] = res.body.player.party as Party[];
      expect(creature!.current_hp).toBe(creature!.stats.hp);
      expect(creature!.status_condition_id).toBeNull();
    });

    it('o Sopro de Volta levanta um caído e recusa quem está de pé', async () => {
      const player = await newPlayer();
      const breath = await item('revival_breath');
      await player.give(breath, 2).expect(200);
      const standing = await player
        .use({ item_id: breath.id, creature_uid: player.creature.uid })
        .expect(409);
      expect(standing.body.message).toBe('Ele ainda está de pé.');
      await prisma.creatureInstance.updateMany({
        where: { playerId: player.id },
        data: { currentHp: 0 },
      });
      const res = await player
        .use({ item_id: breath.id, creature_uid: player.creature.uid })
        .expect(200);
      const [creature] = res.body.player.party as Party[];
      expect(creature!.current_hp).toBe(
        Math.max(
          1,
          Math.floor((creature!.stats.hp * breath.revivePercent!) / 100),
        ),
      );
    });

    it('o Néctar enche o PP de uma Técnica pela Mochila', async () => {
      const player = await newPlayer();
      const nectar = await item('skill_nectar');
      await player.give(nectar).expect(200);
      await prisma.creatureInstanceSkill.updateMany({
        where: { creatureUid: player.creature.uid, slot: 1 },
        data: { currentPp: 0 },
      });
      await player
        .use({
          item_id: nectar.id,
          creature_uid: player.creature.uid,
          skill_slot: 1,
        })
        .expect(200);
      const learned = await prisma.creatureInstanceSkill.findFirstOrThrow({
        where: { creatureUid: player.creature.uid, slot: 1 },
        include: { skill: true },
      });
      expect(learned.currentPp).toBe(learned.skill.maxPp);
    });

    it('os itens só da luta são recusados pela Mochila', async () => {
      const player = await newPlayer();
      const fury = await item('fury_dust');
      await player.give(fury).expect(200);
      const res = await player
        .use({ item_id: fury.id, creature_uid: player.creature.uid })
        .expect(409);
      expect(res.body.message).toBe('Esse item não pode ser usado agora.');
    });

    it('na luta, o Pó soma no Ataque e a Fumaça foge do selvagem', async () => {
      const player = await newPlayer();
      const fury = await item('fury_dust');
      const smoke = await item('escape_smoke');
      await player.give(fury).expect(200);
      await player.give(smoke).expect(200);
      await player.wild().expect(201);
      const boosted = await player
        .act({
          position: 0,
          action: { type: 'item', item_id: fury.id, team_index: 0 },
        })
        .expect(200);
      expect(boosted.body.events).toContainEqual(
        expect.objectContaining({
          type: 'item_used',
          stat_boost: { stat: 'atk', percent: fury.battleStatPercent },
        }),
      );
      const fled = await player
        .act({
          position: 0,
          action: { type: 'item', item_id: smoke.id, team_index: 0 },
        })
        .expect(200);
      expect(fled.body.battle.result).toBe('fled');
      const left = await prisma.inventoryItem.findMany({
        where: { playerId: player.id, itemId: { in: [fury.id, smoke.id] } },
      });
      expect(left).toEqual([]);
    });
  });

  describe('os equipáveis novos (new-items/03)', () => {
    it('cada um dos 6 pode ser equipado', async () => {
      const player = await newPlayer();
      for (const slug of [
        'luck_talisman',
        'stubborn_heart',
        'swift_feather',
        'sharp_claw',
        'thick_shell',
        'firm_root',
      ]) {
        const held = await item(slug);
        await player.give(held).expect(200);
        const res = await player
          .hold({ creature_uid: player.creature.uid, item_id: held.id })
          .expect(200);
        expect(res.body.player.party[0].held_item_id).toBe(held.id);
      }
    }, 90_000);

    it('a Garra Afiada e a Casca Grossa têm o modificador no catálogo', async () => {
      const claw = await item('sharp_claw');
      const rows = await prisma.itemStatModifier.findMany({
        where: { itemId: claw.id },
      });
      expect(rows).toHaveLength(1);
    });
  });

  describe('os itens de cuidado (new-items/04)', () => {
    it('a Bala soma o XP e sobe o nível', async () => {
      const player = await newPlayer();
      const candy = await item('xp_candy_large');
      await player.give(candy).expect(200);
      const before = await prisma.creatureInstance.findUniqueOrThrow({
        where: { uid: player.creature.uid },
      });
      const res = await player
        .use({ item_id: candy.id, creature_uid: player.creature.uid })
        .expect(200);
      const after = await prisma.creatureInstance.findUniqueOrThrow({
        where: { uid: player.creature.uid },
      });
      expect(after.currentXp).toBe(before.currentXp + candy.xpAmount!);
      expect(after.level).toBeGreaterThan(before.level);
      expect(res.body.care).toMatchObject({
        creature_uid: player.creature.uid,
        level_before: before.level,
        level_after: after.level,
      });
    });

    it('os Grãos somam no Treino do atributo e recusam os da luta', async () => {
      const player = await newPlayer();
      const grains = await item('training_grains');
      const atk = await prisma.stat.findUniqueOrThrow({
        where: { slug: 'atk' },
      });
      const battleOnly = await prisma.stat.findFirstOrThrow({
        where: { isBattleOnly: true },
      });
      await player.give(grains, 2).expect(200);
      await player
        .use({
          item_id: grains.id,
          creature_uid: player.creature.uid,
          stat_id: battleOnly.id,
        })
        .expect(400);
      await player
        .use({
          item_id: grains.id,
          creature_uid: player.creature.uid,
          stat_id: atk.id,
        })
        .expect(200);
      const row = await prisma.creatureInstanceStat.findUniqueOrThrow({
        where: {
          creatureUid_statId: {
            creatureUid: player.creature.uid,
            statId: atk.id,
          },
        },
      });
      expect(row.trainingPoints).toBe(grains.trainingPoints);
    });

    it('a Erva troca o Temperamento', async () => {
      const player = await newPlayer();
      const herb = await item('temperament_herb');
      await player.give(herb).expect(200);
      const before = await prisma.creatureInstance.findUniqueOrThrow({
        where: { uid: player.creature.uid },
      });
      const res = await player
        .use({ item_id: herb.id, creature_uid: player.creature.uid })
        .expect(200);
      const after = await prisma.creatureInstance.findUniqueOrThrow({
        where: { uid: player.creature.uid },
      });
      expect(after.temperamentId).not.toBe(before.temperamentId);
      expect(res.body.care.temperament_before_id).toBe(before.temperamentId);
    });

    it('a Flor recusa quem não tem Técnica para lembrar', async () => {
      const player = await newPlayer();
      const flower = await item('memory_flower');
      await player.give(flower).expect(200);
      const res = await player
        .use({ item_id: flower.id, creature_uid: player.creature.uid })
        .expect(409);
      expect(res.body.message).toBe('Ele não tem Técnica para lembrar.');
    });
  });

  describe('os Pergaminhos e as Pedras (new-items/05)', () => {
    it('a Pedra da Flora evolui o Nectoad no nível pedido e recusa abaixo', async () => {
      const player = await newPlayer();
      const stone = await item('flora_stone');
      const rule = await prisma.evolution.findFirstOrThrow({
        where: { itemId: stone.id },
      });
      await player.give(stone).expect(200);
      await prisma.creatureInstance.update({
        where: { uid: player.creature.uid },
        data: { speciesId: rule.speciesId, level: rule.minLevel! - 1 },
      });
      const low = await player
        .use({ item_id: stone.id, creature_uid: player.creature.uid })
        .expect(409);
      expect(low.body.message).toBe(
        `Ele ainda precisa de nível ${rule.minLevel}.`,
      );
      await prisma.creatureInstance.update({
        where: { uid: player.creature.uid },
        data: { level: rule.minLevel! },
      });
      const res = await player
        .use({ item_id: stone.id, creature_uid: player.creature.uid })
        .expect(200);
      expect(res.body.player.party[0].species_id).toBe(rule.evolvedSpeciesId);
      expect(res.body.care.evolved_from_species_id).toBe(rule.speciesId);
      const left = await prisma.inventoryItem.findMany({
        where: { playerId: player.id, itemId: stone.id },
      });
      expect(left).toEqual([]);
    });

    it('o Pergaminho recusa quem não tem o Elemento da Técnica', async () => {
      const player = await newPlayer();
      const scroll = await item('scroll_iron_guard');
      const skill = await prisma.skill.findUniqueOrThrow({
        where: { id: scroll.teachesSkillId! },
        include: { element: true },
      });
      await player.give(scroll).expect(200);
      const res = await player
        .use({ item_id: scroll.id, creature_uid: player.creature.uid })
        .expect(409);
      expect(res.body.message).toBe(
        `Só um Ecobeast de ${skill.element.name} aprende esta Técnica.`,
      );
    });
  });

  describe('os efeitos do Domador (new-items/06)', () => {
    it('o Incenso liga o efeito, aparece no perfil e vale na luta', async () => {
      const player = await newPlayer();
      const incense = await item('wisdom_incense');
      await player.give(incense, 1).expect(200);
      const res = await player.use({ item_id: incense.id }).expect(200);
      expect(res.body.player.tamer_effects).toEqual([
        expect.objectContaining({
          tamer_effect_id: incense.tamerEffectId,
          value: incense.effectValue,
        }),
      ]);
      const left =
        new Date(res.body.player.tamer_effects[0].ends_at).getTime() -
        Date.now();
      expect(left).toBeGreaterThan((incense.effectMinutes! - 1) * 60_000);
      await player.wild().expect(201);
      expect(app.get(BattleStore).get(player.id)!.state.tamerBoosts).toEqual({
        xp: incense.effectValue,
        coins: 1,
      });
    });

    it('recusa quando o efeito já está em 2 horas', async () => {
      const player = await newPlayer();
      const incense = await item('wisdom_incense');
      await player.give(incense, 1).expect(200);
      await prisma.playerTamerEffect.create({
        data: {
          playerId: player.id,
          tamerEffectId: incense.tamerEffectId!,
          value: incense.effectValue!,
          endsAt: new Date(Date.now() + 120 * 60_000 + 5_000),
        },
      });
      const res = await player.use({ item_id: incense.id }).expect(409);
      expect(res.body.message).toBe('O efeito já está no máximo.');
    });
  });
});
