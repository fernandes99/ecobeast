import { Module } from '@nestjs/common';
import { EnergyModule } from '../energy/energy.module.js';
import { AuthModule } from '../auth/auth.module.js';
import { CodexModule } from '../codex/codex.module.js';
import { BattleModule } from '../battle/battle.module.js';
import { IslandsModule } from '../islands/islands.module.js';
import { RankedModule } from '../ranked/ranked.module.js';
import { WeatherModule } from '../weather/weather.module.js';
import { BoardBattleController } from './board-battle.controller.js';
import { BoardBattleService } from './board-battle.service.js';
import { LeagueController } from './league.controller.js';

@Module({
  imports: [
    AuthModule,
    CodexModule,
    BattleModule,
    IslandsModule,
    RankedModule,
    WeatherModule,
    EnergyModule,
  ],
  controllers: [BoardBattleController, LeagueController],
  providers: [BoardBattleService],
})
export class BoardBattleModule {}
