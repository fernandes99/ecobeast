import { ApiProperty } from '@nestjs/swagger';

export class ConditionProgressDto {
  @ApiProperty({ description: 'Quantos já foram cumpridos.', example: 1 })
  done: number;

  @ApiProperty({ description: 'Quantos a ilha pede.', example: 3 })
  required: number;
}

export class IslandProgressDto {
  @ApiProperty({
    type: ConditionProgressDto,
    required: false,
    description:
      'Os Domadores postos no mapa que contam, menos os Mestres de Arena.',
  })
  tamers?: ConditionProgressDto;

  @ApiProperty({
    type: ConditionProgressDto,
    required: false,
    description: 'As Arenas da ilha.',
  })
  arenas?: ConditionProgressDto;

  @ApiProperty({
    type: ConditionProgressDto,
    required: false,
    description: 'As missões que contam, de NPCs postos, entregues.',
  })
  quests?: ConditionProgressDto;
}

export class ArchipelagoIslandDto {
  @ApiProperty({
    type: Number,
    nullable: true,
    example: 1199,
    description: 'Nulo nas ilhas escondidas.',
  })
  id: number | null;

  @ApiProperty({ description: 'A posição no Arquipélago.', example: 1 })
  order: number;

  @ApiProperty({
    enum: ['open', 'next', 'hidden'],
    description:
      '`open`: aberta para entrar; `next`: a próxima a abrir, trancada; ' +
      '`hidden`: trancada, mais adiante, sem id nem nome.',
  })
  state: 'open' | 'next' | 'hidden';

  @ApiProperty({
    type: String,
    nullable: true,
    example: 'Liora',
    description: 'O nome da versão publicada; nulo nas escondidas.',
  })
  name: string | null;

  @ApiProperty({
    type: IslandProgressDto,
    required: false,
    description:
      'Só na ilha da vez: o que falta para abrir a próxima. Uma condição que ' +
      'a ilha não tem não vem.',
  })
  progress?: IslandProgressDto;
}

export class ArchipelagoResponseDto {
  @ApiProperty({
    type: [ArchipelagoIslandDto],
    description: 'As ilhas publicadas do Arquipélago, em ordem.',
  })
  islands: ArchipelagoIslandDto[];
}
