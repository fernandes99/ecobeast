import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { PlayerModule } from '../player/player.module.js';
import { GooglePlayApi, GooglePlayHttpApi } from './google-play.js';
import { PearlRefundsService } from './pearl-refunds.service.js';
import { PearlStoreService } from './pearl-store.service.js';
import { PearlsController } from './pearls.controller.js';

@Module({
  imports: [AuthModule, PlayerModule],
  controllers: [PearlsController],
  providers: [
    { provide: GooglePlayApi, useClass: GooglePlayHttpApi },
    PearlStoreService,
    PearlRefundsService,
  ],
})
export class PearlsModule {}
