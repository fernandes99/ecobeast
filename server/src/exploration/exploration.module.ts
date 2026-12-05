import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { CountersModule } from '../counters/counters.module.js';
import { GroundItemsModule } from '../ground-items/ground-items.module.js';
import { IslandsModule } from '../islands/islands.module.js';
import { QuestsModule } from '../quests/quests.module.js';
import { WeatherModule } from '../weather/weather.module.js';
import { ExplorationController } from './exploration.controller.js';
import { ExplorationService } from './exploration.service.js';
import { ExplorationStoreModule } from './exploration-store.module.js';
import { ExploreIntroController } from './explore-intro.controller.js';
import { ExploreIntroService } from './explore-intro.service.js';

@Module({
  imports: [
    AuthModule,
    IslandsModule,
    CountersModule,
    ExplorationStoreModule,
    QuestsModule,
    GroundItemsModule,
    WeatherModule,
  ],
  controllers: [ExplorationController, ExploreIntroController],
  providers: [ExplorationService, ExploreIntroService],
  exports: [ExplorationStoreModule],
})
export class ExplorationModule {}
