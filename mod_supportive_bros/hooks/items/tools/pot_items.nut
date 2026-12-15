// =========================================================================================
// Supportive Bros - Multi-Use Pots & Flasks (2 Uses, N/2 Display)
// =========================================================================================
// Gives all 6 throwable pots/flasks (Fire Pot, Flash Pot, Smoke Pot, Gravedust Pot,
// Acid Flask, Holy Water) 2 uses tracked via m.Condition / m.ConditionMax (2.0 / 2.0),
// displayed as N/2 on the item icon and never refilled by tools or company ammo.
// =========================================================================================

local potItemPaths = [
	"scripts/items/tools/fire_bomb_item",
	"scripts/items/tools/daze_bomb_item",
	"scripts/items/tools/smoke_bomb_item",
	"scripts/items/tools/acid_flask_item",
	"scripts/items/tools/holy_water_item",
	"scripts/items/tools/rf_grave_chill_bomb_item"
];

foreach (path in potItemPaths)
{
	::SupportiveBros.HooksMod.hook(path, function(q) {
		q.m.SB_UsesManaged <- true;
		q.m.SB_SuppressConsume <- false;

		q.create = @(__original) function()
		{
			__original();
			this.m.Condition = 2.0;
			this.m.ConditionMax = 2.0;
		}

		q.isAmountShown = @() function()
		{
			return true;
		}

		q.getAmountString = @() function()
		{
			return "" + ::Math.floor(this.m.Condition) + "/" + ::Math.floor(this.m.ConditionMax);
		}

		q.getAmountColor = @() function()
		{
			return this.m.Condition <= 1.0 ? ::Const.UI.Color.NegativeValue : "#ffffff";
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
			if (this.m.ConditionMax <= 0) return this.m.Value;
			return ::Math.floor(this.m.Value * (this.m.Condition / this.m.ConditionMax));
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			local usesText = "Has [color=" + ::Const.UI.Color.PositiveValue + "]" + ::Math.floor(this.m.Condition) + "/" + ::Math.floor(this.m.ConditionMax) + "[/color] uses remaining before being consumed";
			local replaced = false;

			foreach (entry in ret)
			{
				if ("text" in entry && typeof entry.text == "string" && entry.text.find("destroyed on use") != null)
				{
					entry.text = usesText;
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
					text = usesText
				});
			}

			return ret;
		}

		q.onDeserialize = @(__original) function( _in )
		{
			__original(_in);
			if (this.m.Condition <= 0.0)
			{
				this.m.Condition = 1.0;
			}
			else if (this.m.Condition > this.m.ConditionMax)
			{
				this.m.Condition = this.m.ConditionMax;
			}
		}

		// Intercepts removeSelf() when triggered by Reforged's rf_sling_* skills
		q.removeSelf = @(__original) function()
		{
			if (this.m.SB_SuppressConsume)
			{
				this.m.SB_SuppressConsume = false;
				this.m.Condition = ::Math.max(0.0, this.m.Condition - 1.0);
				if (this.m.Condition <= 0.0)
				{
					return __original();
				}
				return;
			}
			return __original();
		}
	});
}

// Hook all 6 offhand throw skills (which consume the offhand item via unequip)
local throwSkillPaths = [
	"scripts/skills/actives/throw_fire_bomb_skill",
	"scripts/skills/actives/throw_daze_bomb_skill",
	"scripts/skills/actives/throw_smoke_bomb_skill",
	"scripts/skills/actives/throw_acid_flask",
	"scripts/skills/actives/throw_holy_water",
	"scripts/skills/actives/rf_throw_grave_chill_bomb_skill"
];

foreach (skillPath in throwSkillPaths)
{
	::SupportiveBros.HooksMod.hook(skillPath, function(q) {
		q.onUse = @(__original) function( _user, _targetTile )
		{
			local pot = _user.getItems().getItemAtSlot(::Const.ItemSlot.Offhand);
			local keepPot = (pot != null && ("SB_UsesManaged" in pot.m) && pot.m.Condition > 1.0);
			if (keepPot)
			{
				pot.m.Condition = ::Math.max(1.0, pot.m.Condition - 1.0);
			}

			local ret = __original(_user, _targetTile);

			if (keepPot && _user.isAlive() && _user.getItems().getItemAtSlot(::Const.ItemSlot.Offhand) == null)
			{
				_user.getItems().equip(pot);
			}

			return ret;
		}
	});
}

// Hook all 5 Reforged sling-pot skills (which consume the bag item via getItem().removeSelf())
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
			if (pot != null && !pot.isNull() && ("SB_UsesManaged" in pot.m))
			{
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
