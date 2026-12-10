import { ApiProperty } from '@nestjs/swagger';
import { IsIn, IsInt, IsOptional, ValidateIf } from 'class-validator';

export const INVALID_ITEM = 'Esse item não existe.';
export const MAX_BUY_QUANTITY = 99;
export const INVALID_QUANTITY = `A quantidade vai de 1 a ${MAX_BUY_QUANTITY}.`;
const BUY_QUANTITIES = Array.from(
  { length: MAX_BUY_QUANTITY },
  (_, index) => index + 1,
);

export const SHOP_CURRENCIES = ['coins', 'pearls'] as const;
export type ShopCurrency = (typeof SHOP_CURRENCIES)[number];
export const INVALID_CURRENCY = 'A moeda é `coins` ou `pearls`.';

export class BuyItemBodyDto {
  @ApiProperty({ description: 'Id do item.', example: 4 })
  @IsInt({ message: INVALID_ITEM })
  item_id: number;
}

export class ShopBuyBodyDto extends BuyItemBodyDto {
  @ApiProperty({
    description: `Quantas unidades, de 1 a ${MAX_BUY_QUANTITY}. Sem ela, 1.`,
    example: 3,
    required: false,
  })
  @IsOptional()
  // Uma regra só, para a mensagem não sair repetida.
  @IsIn(BUY_QUANTITIES, { message: INVALID_QUANTITY })
  quantity?: number;

  @ApiProperty({
    description: 'A moeda da compra. Sem ela, `coins`.',
    enum: SHOP_CURRENCIES,
    required: false,
  })
  @IsOptional()
  @IsIn(SHOP_CURRENCIES, { message: INVALID_CURRENCY })
  currency?: ShopCurrency;
}

export class UseItemBodyDto extends BuyItemBodyDto {
  // Sem validação: um uid inválido é só um Ecobeast que não está na equipe.
  @ApiProperty({
    description: 'O `uid` de um Ecobeast da equipe.',
    example: '0b5c2f4e-8d1a-4c3b-9e7f-1a2b3c4d5e6f',
  })
  creature_uid: string;
}

export class HoldItemBodyDto {
  // Sem validação: um uid inválido é só um Ecobeast que não existe.
  @ApiProperty({
    description:
      'O `uid` de um Ecobeast do jogador, da equipe ou do Santuário.',
    example: '0b5c2f4e-8d1a-4c3b-9e7f-1a2b3c4d5e6f',
  })
  creature_uid: string;

  @ApiProperty({
    description: 'O id do item equipável; nulo tira o item.',
    example: 19,
    nullable: true,
    type: Number,
  })
  @ValidateIf((body: HoldItemBodyDto) => body.item_id !== null)
  @IsInt({ message: INVALID_ITEM })
  item_id: number | null;
}
