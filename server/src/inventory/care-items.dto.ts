import { ApiProperty } from '@nestjs/swagger';
import { PlayerResponseDto } from '../player/player.dto.js';

export class CareResultDto {
  @ApiProperty({ description: 'O Ecobeast que recebeu o item.' })
  creature_uid: string;

  @ApiProperty({
    description: 'Na Bala: o nível antes e depois; nos outros, iguais.',
    example: 12,
  })
  level_before: number;

  @ApiProperty({ example: 14 })
  level_after: number;

  @ApiProperty({
    description: 'As Técnicas aprendidas sozinhas (Bala, Flor, Pergaminho).',
    type: [Number],
  })
  learned_skill_ids: number[];

  @ApiProperty({
    description:
      'As Técnicas que esperam a escolha de qual esquecer, pela rota de progressão.',
    type: [Number],
  })
  pending_skill_ids: number[];

  @ApiProperty({
    description:
      'A Evolução oferecida pela Bala, que espera a escolha pela rota de progressão; nula sem.',
    nullable: true,
    type: Number,
  })
  evolution_species_id: number | null;

  @ApiProperty({
    description: 'Na Erva: o Temperamento antigo; nulo nos outros.',
    nullable: true,
    type: Number,
  })
  temperament_before_id: number | null;

  @ApiProperty({
    description:
      'Na Pedra (new-items/05): a espécie de antes, já evoluída; nula nos outros.',
    nullable: true,
    type: Number,
  })
  evolved_from_species_id: number | null;
}

export class CareUseResponseDto extends PlayerResponseDto {
  @ApiProperty({
    description:
      'O resumo dos itens que mudam o Ecobeast (new-items/04); nulo nos outros.',
    type: () => CareResultDto,
    nullable: true,
  })
  care: CareResultDto | null;
}
