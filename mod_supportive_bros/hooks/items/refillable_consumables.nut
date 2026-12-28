// =========================================================================================
// Supportive Bros - Refillable Tactical Consumables (1 Use Per Battle, Refilled After Battle)
// =========================================================================================
// Updates all 12 in-battle tactical consumables (Bandages, Antidote, Poisons, Pots/Flasks,
// and Throwing Nets) to have 1 use per battle (1/1 -> 0/1) and automatically refill after
// battle using Medical Supplies, Tools, and/or Ammunition just like quivers.
// Crafting is the only way to acquire these consumables (removed from stores & enemy loot).
//
// Pre-battle stash potions & mushrooms retain normal single-use consumption behavior.
// =========================================================================================

local consumableConfigs = [
	// --- Group A: Bag Accessories (used via active skills in battle) ---
	{ Script = "scripts/items/accessory/bandage_item",         Kind = "bag",     Value = 150,  Med = 2, Tools = 0, Ammo = 0 },
	{ Script = "scripts/items/accessory/antidote_item",        Kind = "bag",     Value = 600,  Med = 4, Tools = 0, Ammo = 0 },
	{ Script = "scripts/items/accessory/poison_item",          Kind = "bag",     Value = 500,  Med = 4, Tools = 0, Ammo = 0 },
	{ Script = "scripts/items/accessory/spider_poison_item",   Kind = "bag",     Value = 700,  Med = 5, Tools = 0, Ammo = 0 },

	// --- Group B: Offhand / Bag Throwable Pots, Flasks & Nets ---
	{ Script = "scripts/items/tools/throwing_net",             Kind = "offhand", Value = 250,  Med = 0, Tools = 3, Ammo = 0 },
	{ Script = "scripts/items/tools/reinforced_throwing_net",  Kind = "offhand", Value = 650,  Med = 0, Tools = 5, Ammo = 0 },
	{ Script = "scripts/items/tools/smoke_bomb_item",          Kind = "offhand", Value = 1400, Med = 0, Tools = 3, Ammo = 4 },
	{ Script = "scripts/items/tools/daze_bomb_item",           Kind = "offhand", Value = 1500, Med = 0, Tools = 3, Ammo = 5 },
	{ Script = "scripts/items/tools/fire_bomb_item",           Kind = "offhand", Value = 1800, Med = 0, Tools = 4, Ammo = 6 },
	{ Script = "scripts/items/tools/rf_grave_chill_bomb_item", Kind = "offhand", Value = 1600, Med = 4, Tools = 0, Ammo = 4 },
	{ Script = "scripts/items/tools/acid_flask_item",          Kind = "offhand", Value = 1400, Med = 4, Tools = 3, Ammo = 0 },
	{ Script = "scripts/items/tools/holy_water_item",          Kind = "offhand", Value = 1200, Med = 6, Tools = 0, Ammo = 0 }
];

local function hookConsumable( _cfg )
{
	::SupportiveBros.HooksMod.hook(_cfg.Script, function(q) {
		q.m.SB_Refillable <- true;
		q.m.SB_RefillMedicine <- _cfg.Med;
		q.m.SB_RefillTools <- _cfg.Tools;
		q.m.SB_RefillAmmo <- _cfg.Ammo;
		q.m.SB_SuppressConsume <- false;

		q.create = @(__original) function()
		{
			__original();
			this.m.Condition = 1.0;
			this.m.ConditionMax = 1.0;
			this.m.Value = _cfg.Value;
			this.m.IsDroppedAsLoot = false;
		}

		q.isAmountShown = @() function()
		{
			return true;
		}

		q.getAmountString = @() function()
		{
			return this.m.Condition >= 1.0 ? "1/1" : "0/1";
		}

		q.getAmountColor = @() function()
		{
			return this.m.Condition >= 1.0 ? "#ffffff" : ::Const.UI.Color.NegativeValue;
		}

		q.isToBeRepaired = @() function()
		{
			return false;
		}

		q.setToBeRepaired = @() function( _r )
		{
			return false;
		}

		q.getValue = @() function()
		{
			return this.m.Condition >= 1.0 ? this.m.Value : ::Math.floor(this.m.Value * 0.8);
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			local costStr = ::SupportiveBros.formatRefillCostString(this.m.SB_RefillMedicine, this.m.SB_RefillTools, this.m.SB_RefillAmmo);
			local refillLine = "One use per battle. Refills after battle using " + costStr;

			local replaced = false;
			foreach (entry in ret)
			{
				if (!("text" in entry) || typeof entry.text != "string") continue;

				if (entry.text.find("destroyed on use") != null)
				{
					entry.text = refillLine;
					replaced = true;
					break;
				}
			}

			if (!replaced)
			{
				ret.push({
					id = 65,
					type = "text",
					icon = "ui/icons/special.png",
					text = refillLine
				});
			}

			if (this.m.Condition < 1.0)
			{
				ret.push({
					id = 68,
					type = "text",
					icon = "ui/tooltips/warning.png",
					text = ::MSU.Text.colorNegative("Empty — requires ") + costStr + ::MSU.Text.colorNegative(" to refill")
				});
			}

			return ret;
		}

		q.onDeserialize = @(__original) function( _in )
		{
			__original(_in);
			this.m.Condition = (this.m.Condition >= 1.0) ? 1.0 : 0.0;
		}

		q.SB_consumeUse <- function()
		{
			this.m.Condition = 0.0;

			if (this.getContainer() != null && this.isEquipped())
			{
				this.updateAppearance();
			}
		}

		q.removeSelf = @(__original) function()
		{
			if (this.m.SB_SuppressConsume)
			{
				this.m.SB_SuppressConsume = false;
				this.SB_consumeUse();
				return;
			}
			return __original();
		}

		if (_cfg.Kind == "offhand")
		{
			q.updateAppearance = @(__original) function()
			{
				__original();
				if (this.getContainer() != null && this.isEquipped() && this.m.Condition < 1.0)
				{
					if (this.m.SlotType == ::Const.ItemSlot.Offhand)
					{
						this.getContainer().getAppearance().Shield = "";
						this.getContainer().updateAppearance();
					}
				}
			}
		}
	});
}

foreach (cfg in consumableConfigs)
{
	hookConsumable(cfg);
}

// -----------------------------------------------------------------------------------------
// Antidote Active Skill Hook (drink_antidote_skill)
// -----------------------------------------------------------------------------------------
// - Also cures Swarm of Insects, Sickness, Intoxication, and Acid (including Lindwurm Acid)
//   in addition to all stacks of Goblin Poison and Spider Poison.
// - With Battle Medic (perk.sb_healer): usable even while self or target is Engaged in Melee.
// - Consumes 1/1 battle use instead of destroying the item (works for both self & allies).
// -----------------------------------------------------------------------------------------
::SupportiveBros.HooksMod.hook("scripts/skills/actives/drink_antidote_skill", function(q) {
	q.create = @(__original) function()
	{
		__original();
		if ("CurablePoisonIds" in this.m)
		{
			local extraCurables = [
				"effects.insect_swarm",
				"injury.sickness",
				"effects.hd_intoxication",
				"effects.acid",
				"effects.lindwurm_acid"
			];
			foreach (effID in extraCurables)
			{
				if (this.m.CurablePoisonIds.find(effID) == null)
				{
					this.m.CurablePoisonIds.push(effID);
				}
			}
		}
	}

	q.onAfterUpdate = @(__original) function( _properties )
	{
		__original(_properties);
		if (this.getContainer().hasSkill("perk.sb_healer"))
		{
			this.m.HD_UsableWhileEngagedInMelee = true;
		}
		else
		{
			this.m.HD_UsableWhileEngagedInMelee = false;
		}
	}

	q.isUsable = @(__original) function()
	{
		if (!__original()) return false;
		local actor = this.getContainer().getActor();
		return ::SupportiveBros.findChargedConsumable(actor, "accessory.antidote", this.getItem()) != null;
	}

	q.onVerifyTarget = @() function( _originTile, _targetTile )
	{
		if (!this.skill.onVerifyTarget(_originTile, _targetTile)) return false;

		local target = _targetTile.getEntity();
		if (target == null || !this.getContainer().getActor().isAlliedWith(target)) return false;
		if (!this.getContainer().hasSkill("perk.sb_healer") && target.HD_isEngagedInMelee()) return false;

		return true;
	}

	q.getTooltip = @() function()
	{
		local ret = this.skill.getDefaultUtilityTooltip();
		local isMedic = this.getContainer().hasSkill("perk.sb_healer");
		local targetText = isMedic
			? "Target yourself or an adjacent ally (even while [Engaged in Melee|Concept.ZoneOfControl]). Cure Poisons, Acid, [$ $|Skill+insect_swarm_effect], [$ $|Skill+sickness_injury], and [$ $|Skill+hd_intoxication_effect], and grant [$ $|Skill+antidote_effect]"
			: "Target yourself or an adjacent ally who is not [Engaged in Melee|Concept.ZoneOfControl]. Cure Poisons, Acid, [$ $|Skill+insect_swarm_effect], [$ $|Skill+sickness_injury], and [$ $|Skill+hd_intoxication_effect], and grant [$ $|Skill+antidote_effect]";

		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString(targetText)
		});

		local actor = this.getContainer().getActor();
		if (::SupportiveBros.findChargedConsumable(actor, "accessory.antidote", this.getItem()) == null)
		{
			ret.push({
				id = 45,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Empty — will be refilled after battle")
			});
		}

		return ret;
	}

	q.onUse = @(__original) function( _user, _targetTile )
	{
		local item = ::SupportiveBros.findChargedConsumable(_user, "accessory.antidote", this.getItem());
		if (item != null)
		{
			this.setItem(item);
		}

		if (_user.isPlayerControlled() && item != null && ("SB_SuppressConsume" in item.m))
		{
			item.m.SB_SuppressConsume = true;
		}

		local ret = __original(_user, _targetTile);

		if (item != null && !item.isNull() && ("SB_SuppressConsume" in item.m))
		{
			item.m.SB_SuppressConsume = false;
		}

		return ret;
	}
});

// -----------------------------------------------------------------------------------------
// Offhand Throw Skills (6 Pots/Flasks + Throwing Net / Reinforced Throwing Net)
// -----------------------------------------------------------------------------------------
local offhandThrowSkillPaths = [
	"scripts/skills/actives/throw_fire_bomb_skill",
	"scripts/skills/actives/throw_daze_bomb_skill",
	"scripts/skills/actives/throw_smoke_bomb_skill",
	"scripts/skills/actives/throw_acid_flask",
	"scripts/skills/actives/throw_holy_water",
	"scripts/skills/actives/rf_throw_grave_chill_bomb_skill",
	"scripts/skills/actives/throw_net"
];

foreach (skillPath in offhandThrowSkillPaths)
{
	::SupportiveBros.HooksMod.hook(skillPath, function(q) {
		q.isUsable = @(__original) function()
		{
			if (!__original()) return false;

			// Reforged sling skills inherit from throw_* skills (IDs start with "actives.sling_")
			if (this.getID().find("actives.sling_") == 0)
			{
				local bagItem = this.getItem();
				if (bagItem == null || bagItem.isNull()) return false;
				return ::SupportiveBros.findChargedConsumable(this.getContainer().getActor(), bagItem.getID(), bagItem) != null;
			}

			local offhand = this.getContainer().getActor().getItems().getItemAtSlot(::Const.ItemSlot.Offhand);
			if (offhand != null && ("SB_Refillable" in offhand.m) && offhand.m.Condition < 1.0)
			{
				return false;
			}
			return true;
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			local isEmpty = false;

			if (this.getID().find("actives.sling_") == 0)
			{
				local bagItem = this.getItem();
				if (bagItem != null && !bagItem.isNull())
				{
					isEmpty = (::SupportiveBros.findChargedConsumable(this.getContainer().getActor(), bagItem.getID(), bagItem) == null);
				}
			}
			else
			{
				local offhand = this.getContainer().getActor().getItems().getItemAtSlot(::Const.ItemSlot.Offhand);
				if (offhand != null && ("SB_Refillable" in offhand.m) && offhand.m.Condition < 1.0)
				{
					isEmpty = true;
				}
			}

			if (isEmpty)
			{
				ret.push({
					id = 45,
					type = "text",
					icon = "ui/tooltips/warning.png",
					text = ::MSU.Text.colorNegative("Empty — will be refilled after battle")
				});
			}

			return ret;
		}

		q.onUse = @(__original) function( _user, _targetTile )
		{
			if (!_user.isPlayerControlled() || this.getID().find("actives.sling_") == 0)
			{
				return __original(_user, _targetTile);
			}

			local tool = _user.getItems().getItemAtSlot(::Const.ItemSlot.Offhand);
			local keepTool = (tool != null && ("SB_Refillable" in tool.m));
			if (keepTool)
			{
				tool.m.Condition = 0.0;
			}

			local ret = __original(_user, _targetTile);

			if (keepTool && _user.isAlive() && _user.getItems().getItemAtSlot(::Const.ItemSlot.Offhand) == null)
			{
				_user.getItems().equip(tool);
				tool.updateAppearance();
			}

			return ret;
		}
	});
}

// -----------------------------------------------------------------------------------------
// Reforged Sling-Pot Skills (consume from bag via getItem().removeSelf())
// -----------------------------------------------------------------------------------------
local slingSkillPaths = [
	"scripts/skills/actives/rf_sling_fire_bomb_skill",
	"scripts/skills/actives/rf_sling_daze_bomb_skill",
	"scripts/skills/actives/rf_sling_smoke_bomb_skill",
	"scripts/skills/actives/rf_sling_acid_flask_skill",
	"scripts/skills/actives/rf_sling_holy_water_skill"
];

foreach (slingPath in slingSkillPaths)
{
	::SupportiveBros.HooksMod.hook(slingPath, function(q) {
		q.onUse = @(__original) function( _user, _targetTile )
		{
			local pot = this.getItem();
			if (_user.isPlayerControlled() && pot != null && !pot.isNull() && ("SB_Refillable" in pot.m))
			{
				local charged = ::SupportiveBros.findChargedConsumable(_user, pot.getID(), pot);
				if (charged != null)
				{
					pot = charged;
					this.setItem(charged);
				}
				pot.m.SB_SuppressConsume = true;
			}

			local ret = __original(_user, _targetTile);

			if (pot != null && !pot.isNull() && ("SB_SuppressConsume" in pot.m))
			{
				pot.m.SB_SuppressConsume = false;
			}

			return ret;
		}
	});
}
