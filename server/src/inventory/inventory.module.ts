import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { CountersModule } from '../counters/counters.module.js';
import { BattleModule } from '../battle/battle.module.js';
import { PlayerModule } from '../player/player.module.js';
import { ProgressionModule } from '../progression/progression.module.js';
import { CareItemsService } from './care-items.service.js';
import { TamerItemsService } from './tamer-items.service.js';
import { DebugItemsController } from './debug-items.controller.js';
import { DebugItemsService } from './debug-items.service.js';
import { InventoryController } from './inventory.controller.js';
import { InventoryService } from './inventory.service.js';

@Module({
  imports: [
    AuthModule,
    BattleModule,
    PlayerModule,
    CountersModule,
    ProgressionModule,
  ],
  controllers: [InventoryController, DebugItemsController],
  providers: [
    InventoryService,
    DebugItemsService,
    CareItemsService,
    TamerItemsService,
  ],
})
export class InventoryModule {}
