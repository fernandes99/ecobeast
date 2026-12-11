import { Module } from '@nestjs/common';
import { TamerLevelService } from './tamer-level.service.js';
import { EnergyModule } from '../energy/energy.module.js';

@Module({
  imports: [EnergyModule],
  providers: [TamerLevelService],
  exports: [TamerLevelService],
})
export class TamerLevelModule {}
