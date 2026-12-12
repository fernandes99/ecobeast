import { Injectable } from '@nestjs/common';
import { type MapZone, assignZones } from '../domain/exploration/map-zones.js';
import { placeZoneProps } from '../domain/exploration/map-zone-props.js';
import {
  cropShowcase,
  generateShowcase,
  middleMinute,
  type Showcase,
  SHOWCASE_COLS,
  SHOWCASE_ROWS,
  SHOWCASES,
  type ShowcaseSpecies,
  showcaseCreatures,
} from '../domain/exploration/map-showcase.js';
import { seededRandom } from '../domain/exploration/seeded-random.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { toMapCreatureDto, toPropDto } from './exploration.dto.js';
import type {
  ExploreIntroResponseDto,
  ShowcaseDto,
} from './explore-intro.dto.js';
import { loadSpawnSpecies, loadZones, speciesBornAt } from './spawn-data.js';

/** Os passeantes saem de um sorteio próprio, para o terreno da seed não mudar. */
const CREATURE_SALT = 0x51c0;

/**
 * As paisagens da apresentação do mapa sorteado (explore-intro/01): geradas na primeira
 * chamada e guardadas na memória, porque as seeds são fixas.
 */
@Injectable()
export class ExploreIntroService {
  private cached: Promise<ExploreIntroResponseDto> | null = null;

  constructor(private readonly prisma: PrismaService) {}

  showcases(): Promise<ExploreIntroResponseDto> {
    this.cached ??= this.build().catch((error: unknown) => {
      this.cached = null;
      throw error;
    });
    return this.cached;
  }

  private async build(): Promise<ExploreIntroResponseDto> {
    const [spawnSpecies, zones, phases, rarities] = await Promise.all([
      loadSpawnSpecies(this.prisma),
      loadZones(this.prisma),
      this.prisma.dayPhase.findMany({
        select: { slug: true, startMinute: true },
        orderBy: { startMinute: 'asc' },
      }),
      this.prisma.species.findMany({
        select: { id: true, rarity: { select: { sortOrder: true } } },
      }),
    ]);
    const commonOrder = Math.min(
      ...rarities.map(({ rarity }) => rarity.sortOrder),
    );
    const rare = new Set(
      rarities
        .filter(({ rarity }) => rarity.sortOrder > commonOrder)
        .map(({ id }) => id),
    );
    const species: ShowcaseSpecies[] = spawnSpecies.map((one) => ({
      ...one,
      rare: rare.has(one.speciesId),
    }));
    const showcases: ShowcaseDto[] = [];
    for (const showcase of SHOWCASES) {
      const born = await speciesBornAt(
        this.prisma,
        middleMinute(showcase.dayPart, phases),
      );
      showcases.push(toShowcaseDto(showcase, species, born, zones));
    }
    return { showcases };
  }
}

function toShowcaseDto(
  showcase: Showcase,
  species: readonly ShowcaseSpecies[],
  born: ReadonlySet<number>,
  zones: readonly MapZone[],
): ShowcaseDto {
  const generated = generateShowcase(showcase);
  const { inland, lakes, iceLake, climate, ...shown } = generated;
  const tiles = assignZones(
    generated.tiles,
    generated.seed,
    zones,
    undefined,
    inland,
    iceLake,
    climate,
    lakes,
  );
  const zoned = {
    ...shown,
    tiles,
    props: [
      ...shown.props,
      ...placeZoneProps(tiles, generated.seed, generated, [
        ...inland.flat(),
        ...iceLake,
      ]),
    ],
  };
  const map = cropShowcase(zoned, showcase.window);
  const creatures = showcaseCreatures(
    map,
    showcase.window,
    species,
    born,
    seededRandom(showcase.seed ^ CREATURE_SALT),
  );
  return {
    slug: showcase.slug,
    title: showcase.title,
    day_part: showcase.dayPart,
    window: {
      ...showcase.window,
      cols: SHOWCASE_COLS,
      rows: SHOWCASE_ROWS,
    },
    map: {
      seed: map.seed,
      start: map.start,
      tiles: map.tiles,
      creatures: creatures.map(toMapCreatureDto),
      tamers: [],
      island: null,
      actions: [],
      props: map.props.map(toPropDto),
      trails: [],
      walls: [],
      bridges: map.bridges,
      npcs: [],
    },
  };
}
