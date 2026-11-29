import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { BattleModule } from '../battle/battle.module.js';
import { RankedController } from './ranked.controller.js';
import { RankedService } from './ranked.service.js';

@Module({
  imports: [AuthModule, BattleModule],
  controllers: [RankedController],
  providers: [RankedService],
  exports: [RankedService],
})
export class RankedModule {}
