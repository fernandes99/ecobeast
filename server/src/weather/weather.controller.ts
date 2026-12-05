import { Controller, Get } from '@nestjs/common';
import {
  ApiOkResponse,
  ApiOperation,
  ApiProperty,
  ApiTags,
  ApiTooManyRequestsResponse,
} from '@nestjs/swagger';
import { WeatherService } from './weather.service.js';

const FORECAST = 3;

export class WeatherNowDto {
  @ApiProperty({
    description: 'O tempo do mundo agora (`weathers`).',
    example: 4,
  })
  weather_id: number;

  @ApiProperty({
    description: 'Quantos segundos reais deste tempo já passaram.',
    example: 312.4,
  })
  elapsed_s: number;

  @ApiProperty({
    description: 'Quanto este tempo dura, em segundos reais.',
    example: 900,
  })
  duration_s: number;
}

export class WeatherNextDto {
  @ApiProperty({ example: 2 })
  weather_id: number;

  @ApiProperty({ example: 640 })
  duration_s: number;
}

export class WorldWeatherDto {
  @ApiProperty({
    description:
      'O tempo de antes, que ainda aparece na primeira metade da troca; no primeiro segmento, o próprio tempo de agora.',
    example: 2,
  })
  previous_weather_id: number;

  @ApiProperty({ type: WeatherNowDto })
  current: WeatherNowDto;

  @ApiProperty({
    type: [WeatherNextDto],
    description: `Os ${FORECAST} tempos seguintes, em ordem.`,
  })
  next: WeatherNextDto[];
}

@ApiTags('Tempo do mundo')
@Controller('world-weather')
export class WeatherController {
  constructor(private readonly weather: WeatherService) {}

  @Get()
  @ApiOperation({
    summary: 'O tempo do mundo',
    description:
      'O tempo de agora e os próximos, o mesmo para todos os jogadores, sem a ' +
      'tradução pelo bioma (.specs/weather/architecture.md). O jogo pede e conta ' +
      'sozinho a partir daí; a troca de um tempo para o outro leva 120 s, centrada na fronteira.',
  })
  @ApiOkResponse({ type: WorldWeatherDto })
  @ApiTooManyRequestsResponse({
    description: 'Limite de chamadas por minuto excedido.',
  })
  async get(): Promise<WorldWeatherDto> {
    const now = Date.now();
    const world = await this.weather.worldAt(now);
    const { previous, current } = world.window;
    return {
      previous_weather_id: previous.weatherId,
      current: {
        weather_id: current.weatherId,
        elapsed_s: (now - current.startMs) / 1000,
        duration_s: current.durationMs / 1000,
      },
      next: this.weather.following(world, FORECAST).map((segment) => ({
        weather_id: segment.weatherId,
        duration_s: segment.durationMs / 1000,
      })),
    };
  }
}
