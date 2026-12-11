import { holdChange, isHoldable } from './held-item.js';

const RIBBON = 19;
const SAP = 20;

describe('itens equipáveis (held-items/01)', () => {
  it('é equipável com xp_boost ou com end_turn_heal', () => {
    expect(isHoldable({ xpBoost: 1.05, endTurnHeal: null })).toBe(true);
    expect(isHoldable({ xpBoost: null, endTurnHeal: 16 })).toBe(true);
    expect(isHoldable({ bondBoost: 1 })).toBe(true);
    expect(isHoldable({ xpBoost: null, endTurnHeal: null })).toBe(false);
    expect(isHoldable({})).toBe(false);
  });

  it('os equipáveis da new-items/03 também são equipáveis', () => {
    expect(isHoldable({ statusChanceFactor: 0.5 })).toBe(true);
    expect(isHoldable({ endureOnce: true })).toBe(true);
    expect(isHoldable({ movesFirst: true })).toBe(true);
    expect(isHoldable({ immovable: true })).toBe(true);
    expect(isHoldable({ statModifierCount: 1 })).toBe(true);
    expect(isHoldable({ endureOnce: false, statModifierCount: 0 })).toBe(false);
  });

  it('equipar sem item tira 1 da Mochila e não devolve nada', () => {
    expect(holdChange(null, RIBBON)).toEqual({ take: RIBBON, give: null });
  });

  it('trocar tira o novo e devolve o antigo', () => {
    expect(holdChange(RIBBON, SAP)).toEqual({ take: SAP, give: RIBBON });
  });

  it('tirar devolve o item', () => {
    expect(holdChange(SAP, null)).toEqual({ take: null, give: SAP });
  });

  it('o mesmo item, ou tirar de quem não segura nada, não muda nada', () => {
    expect(holdChange(RIBBON, RIBBON)).toEqual({ take: null, give: null });
    expect(holdChange(null, null)).toEqual({ take: null, give: null });
  });
});
