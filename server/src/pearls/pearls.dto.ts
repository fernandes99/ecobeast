import { ApiProperty } from '@nestjs/swagger';
import { IsString, Length, Matches } from 'class-validator';
import { INVALID_PURCHASE } from './pearl-store.service.js';

export class PearlPurchaseBodyDto {
  @ApiProperty({
    description:
      'O id do produto na Play Console, o `product_id` de `pearl_packs`.',
    example: 'pearls_50',
  })
  @IsString({ message: INVALID_PURCHASE })
  @Matches(/^[a-z0-9][a-z0-9_.]{0,99}$/, { message: INVALID_PURCHASE })
  product_id: string;

  @ApiProperty({ description: 'O token da compra que o Google Play devolveu.' })
  @IsString({ message: INVALID_PURCHASE })
  @Length(1, 4096, { message: INVALID_PURCHASE })
  purchase_token: string;
}
