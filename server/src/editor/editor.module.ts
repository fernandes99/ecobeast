import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { BundleModule } from '../catalog/bundle/bundle.module.js';
import { InteriorsModule } from '../interiors/interiors.module.js';
import { IslandsModule } from '../islands/islands.module.js';
import { EditorGuard } from './editor.guard.js';
import { InteriorsEditorController } from './interiors-editor.controller.js';
import { InteriorsEditorService } from './interiors-editor.service.js';
import { IslandsEditorController } from './islands-editor.controller.js';
import { IslandsEditorService } from './islands-editor.service.js';
import { MapGeneratorController } from './map-generator.controller.js';
import { NpcsEditorController } from './npcs-editor.controller.js';
import { NpcsEditorService } from './npcs-editor.service.js';
import { QuestsEditorController } from './quests-editor.controller.js';
import { QuestsEditorService } from './quests-editor.service.js';
import { PropTypesEditorController } from './prop-types-editor.controller.js';
import { PropTypesEditorService } from './prop-types-editor.service.js';
import { SkillsEditorController } from './skills-editor.controller.js';
import { SkillsEditorService } from './skills-editor.service.js';
import { TamersEditorController } from './tamers-editor.controller.js';
import { TamersEditorService } from './tamers-editor.service.js';
import { VenuesEditorController } from './venues-editor.controller.js';
import { VenuesEditorService } from './venues-editor.service.js';

@Module({
  imports: [AuthModule, BundleModule, InteriorsModule, IslandsModule],
  controllers: [
    InteriorsEditorController,
    IslandsEditorController,
    MapGeneratorController,
    NpcsEditorController,
    PropTypesEditorController,
    QuestsEditorController,
    SkillsEditorController,
    TamersEditorController,
    VenuesEditorController,
  ],
  providers: [
    InteriorsEditorService,
    IslandsEditorService,
    NpcsEditorService,
    PropTypesEditorService,
    QuestsEditorService,
    SkillsEditorService,
    TamersEditorService,
    VenuesEditorService,
    EditorGuard,
  ],
})
export class EditorModule {}
