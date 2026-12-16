import { ApiProperty } from '@nestjs/swagger';

export class FirstStepDto {
  @ApiProperty({ example: 1 })
  id: number;

  @ApiProperty({ example: 'Capture 2 Ecobeasts' })
  title: string;

  @ApiProperty({ description: 'A meta.', example: 2 })
  amount: number;

  @ApiProperty({
    description:
      'O que veio depois da lista começar, de 0 até a meta; o time de batalha conta o de agora.',
    example: 1,
  })
  progress: number;

  @ApiProperty({ description: 'As moedas do presente.', example: 0 })
  coins: number;

  @ApiProperty({ description: 'As Pérolas do presente.', example: 0 })
  pearls: number;

  @ApiProperty({ type: Number, nullable: true, example: 1 })
  item_id: number | null;

  @ApiProperty({ type: Number, nullable: true, example: 3 })
  item_quantity: number | null;

  @ApiProperty({ description: 'Se o presente já foi pego.' })
  claimed: boolean;
}

export class FirstStepsResponseDto {
  @ApiProperty({
    type: [FirstStepDto],
    description:
      'Em ordem; vazia até o Domador ter o Marco `tutorial_concluido`.',
  })
  steps: FirstStepDto[];
}

export class FirstStepClaimResponseDto {
  @ApiProperty({ type: FirstStepDto, description: 'O passo, já pego.' })
  step: FirstStepDto;

  @ApiProperty({ description: 'As moedas depois do presente.', example: 450 })
  coins: number;

  @ApiProperty({ description: 'As Pérolas depois do presente.', example: 10 })
  pearls: number;
}
