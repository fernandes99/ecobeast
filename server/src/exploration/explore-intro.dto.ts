import { ApiProperty } from '@nestjs/swagger';
import { ExplorationMapDto } from './exploration.dto.js';

export class ShowcaseWindowDto {
  @ApiProperty({
    description:
      'A coluna da tela do canto de cima à esquerda (`q + floor(r / 2)`).',
    example: -8,
  })
  col: number;

  @ApiProperty({ description: 'A linha (`r`) do canto de cima.', example: -42 })
  row: number;

  @ApiProperty({ description: 'Quantas colunas.', example: 20 })
  cols: number;

  @ApiProperty({ description: 'Quantas linhas.', example: 48 })
  rows: number;
}

export class ShowcaseDto {
  @ApiProperty({ description: 'A paisagem.', example: 'volcano' })
  slug: string;

  @ApiProperty({ description: 'O nome na placa.', example: 'Vulcão' })
  title: string;

  @ApiProperty({
    description:
      'O slug da parte do dia (`day_phases`) em que a paisagem aparece.',
    example: 'night',
  })
  day_part: string;

  @ApiProperty({
    type: ShowcaseWindowDto,
    description:
      'A janela que a câmera atravessa, sem a margem, em colunas e linhas da tela.',
  })
  window: ShowcaseWindowDto;

  @ApiProperty({
    type: ExplorationMapDto,
    description:
      'O mapa recortado na janela, com a margem, no formato do Explorar: sem ilha, ' +
      'ações, caminhos, paredes, NPCs nem Domadores; `creatures` são só enfeite.',
  })
  map: ExplorationMapDto;
}

export class ExploreIntroResponseDto {
  @ApiProperty({ type: [ShowcaseDto], description: 'As paisagens, na ordem.' })
  showcases: ShowcaseDto[];
}
