// =========================================================================================
// Supportive Bros - Tactical Consumable Crafting Blueprints (4x Material Costs, Single Yield)
// =========================================================================================
// Scales material costs of all refillable tactical consumable recipes to 4x vanilla (and
// 4x Okrane's Crafting Expansion Reforged when mod_CER is loaded), raises crafting crown
// fees, and restores single-item yield on multi-yield recipes (Reforged bombs/flasks and
// CER's Goblin Poison). Pre-battle potions & mushrooms are untouched.
// =========================================================================================

local blueprintConfigs = [
	// Vanilla / Reforged / Hardened tactical consumable blueprints (4x vanilla material counts)
	{ Script = "scripts/crafting/blueprints/antidote_blueprint",                Cost = 200, CompNums = [8],       ForceSingleYield = false },
	{ Script = "scripts/crafting/blueprints/poisoned_oil_blueprint",            Cost = 300, CompNums = [8],       ForceSingleYield = false },
	{ Script = "scripts/crafting/blueprints/reinforced_throwing_net_blueprint", Cost = 200, CompNums = [1, 4],    ForceSingleYield = false },
	{ Script = "scripts/crafting/blueprints/smoke_bomb_blueprint",              Cost = 200, CompNums = [8, 4],    ForceSingleYield = true  },
	{ Script = "scripts/crafting/blueprints/daze_bomb_blueprint",               Cost = 280, CompNums = [8, 4],    ForceSingleYield = true  },
	{ Script = "scripts/crafting/blueprints/fire_bomb_blueprint",               Cost = 400, CompNums = [4, 4],    ForceSingleYield = true  },
	{ Script = "scripts/crafting/blueprints/acid_flask_blueprint",              Cost = 200, CompNums = [4],       ForceSingleYield = true  },
	{ Script = "scripts/crafting/blueprints/rf_grave_chill_bomb_blueprint",     Cost = 200, CompNums = [4, 4, 4], ForceSingleYield = false }
];

// Okrane's Crafting Expansion Reforged (mod_CER) tactical consumable blueprints
if (::Hooks.hasMod("mod_CER"))
{
	blueprintConfigs.extend([
		{ Script = "scripts/crafting/blueprints/goblin_poison_item_blueprint", Cost = 200, CompNums = [4, 4], ForceSingleYield = true  },
		{ Script = "scripts/crafting/blueprints/throwing_net_item_blueprint",  Cost = 200, CompNums = [4],    ForceSingleYield = false },
		{ Script = "scripts/crafting/blueprints/holy_water_item_blueprint",    Cost = 700, CompNums = [4, 8], ForceSingleYield = false }
	]);
}

local function hookBlueprint( _cfg )
{
	::SupportiveBros.HooksMod.hook(_cfg.Script, function(q) {
		q.create = @(__original) function()
		{
			__original();
			this.m.Cost = _cfg.Cost;
			for (local i = 0; i < _cfg.CompNums.len() && i < this.m.PreviewComponents.len(); i++)
			{
				this.m.PreviewComponents[i].Num = _cfg.CompNums[i];
			}
		}

		if (_cfg.ForceSingleYield)
		{
			// Override Reforged's x2 bomb/flask yield and CER's x2 goblin poison yield to 1 permanent item
			q.getName = @() function()
			{
				return this.m.PreviewCraftable.getName();
			}

			q.onCraft = @() function( _stash )
			{
				_stash.add(::new(::IO.scriptFilenameByHash(this.m.PreviewCraftable.ClassNameHash)));
			}
		}
	});
}

foreach (cfg in blueprintConfigs)
{
	hookBlueprint(cfg);
}
