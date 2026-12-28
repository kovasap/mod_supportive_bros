// =========================================================================================
// Supportive Bros - Core Loader
// =========================================================================================

::include("mod_supportive_bros/helpers");
::include("mod_supportive_bros/config/strings");
::include("mod_supportive_bros/config/perk_defs");

// Hooks
::include("mod_supportive_bros/hooks/entity/tactical/actor");
::include("mod_supportive_bros/hooks/entity/tactical/human");
::include("mod_supportive_bros/hooks/config/tactical_entity_common");
::include("mod_supportive_bros/hooks/items/item_container");
::include("mod_supportive_bros/hooks/items/weapons/lute");
::include("mod_supportive_bros/hooks/items/weapons/barbarians/drum_item");
::include("mod_supportive_bros/hooks/items/tools/player_banner");
::include("mod_supportive_bros/hooks/items/refillable_consumables");
::include("mod_supportive_bros/hooks/crafting/consumable_blueprints");
::include("mod_supportive_bros/hooks/states/world/asset_manager");
::include("mod_supportive_bros/hooks/entity/world/settlements/buildings/building");
::include("mod_supportive_bros/hooks/skills/actives/bandage_ally_skill");
::include("mod_supportive_bros/hooks/skills/actives/coat_with_poison_skills");
::include("mod_supportive_bros/hooks/skills/actives/musical_skills");
::include("mod_supportive_bros/hooks/skills/actives/fire_skills");
::include("mod_supportive_bros/hooks/skills/effects/battle_standard_effect");
::include("mod_supportive_bros/hooks/skills/effects/stacking_poisons");
::include("mod_supportive_bros/hooks/skills/perks/perk_rf_menacing");
::include("mod_supportive_bros/hooks/entity/world/settlements/buildings/marketplace_buildings");
