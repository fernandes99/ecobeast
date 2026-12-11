import { Module } from '@nestjs/common';
import { EnergyService } from './energy.service.js';

@Module({
  providers: [EnergyService],
  exports: [EnergyService],
})
export class EnergyModule {}
