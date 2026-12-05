import { Injectable } from '@nestjs/common';
import {
  type WeatherRow,
  type WeatherTable,
  type WeatherWindow,
  nextSegment,
  shownWeatherId,
  weatherTable,
  worldWindowAt,
} from '../domain/weather/weather.js';
import { PrismaService } from '../prisma/prisma.service.js';

export interface WorldWeather {
  table: WeatherTable;
  window: WeatherWindow;
}

/** O tempo do mundo (.specs/weather/architecture.md), lido do catálogo a cada pedido. */
@Injectable()
export class WeatherService {
  private cache: { key: string; window: WeatherWindow } | null = null;

  constructor(private readonly prisma: PrismaService) {}

  async table(): Promise<WeatherTable> {
    const [weathers, transitions, variants] = await Promise.all([
      this.prisma.weather.findMany({ orderBy: { id: 'asc' } }),
      this.prisma.weatherTransition.findMany(),
      this.prisma.weatherBiomeVariant.findMany({
        select: {
          weatherId: true,
          shownWeatherId: true,
          biome: { select: { slug: true } },
        },
      }),
    ]);
    return weatherTable(
      weathers,
      transitions,
      variants.map(({ weatherId, shownWeatherId, biome }) => ({
        weatherId,
        shownWeatherId,
        biomeSlug: biome.slug,
      })),
    );
  }

  async worldAt(nowMs: number): Promise<WorldWeather> {
    const table = await this.table();
    const key = JSON.stringify([
      [...table.weathers.values()],
      [...table.transitions.values()],
    ]);
    const from = this.cache?.key === key ? this.cache.window : undefined;
    const window = worldWindowAt(nowMs, table, from);
    this.cache = { key, window };
    return { table, window };
  }

  /** O tempo que aparece em `mapBiome` em `nowMs`, ou null sem catálogo. */
  async shownAt(
    nowMs: number,
    mapBiome: string,
    phaseSlug: string,
  ): Promise<WeatherRow | null> {
    const { table, window } = await this.worldAt(nowMs);
    const id = shownWeatherId(
      window.current.weatherId,
      mapBiome,
      phaseSlug,
      table,
    );
    return table.weathers.get(id) ?? null;
  }

  /** Os segmentos depois do de agora. */
  following({ table, window }: WorldWeather, count: number) {
    const list = [];
    let segment = window.current;
    for (let i = 0; i < count; i++) {
      segment = nextSegment(segment, table);
      list.push(segment);
    }
    return list;
  }
}
