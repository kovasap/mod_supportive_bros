// =========================================================================================
// Supportive Bros - Poison Application Skills Hook (Poisoner Perk + Refillable 1/1 Use)
// =========================================================================================
// - Consumes 1/1 battle use (setting Condition to 0/1 for post-battle refill) instead of
//   destroying the poison item.
// - With Alchemist T4 Poisoner perk:
//     * Applying poison costs only 2 AP and 5 Fat.
//     * Additionally coats the weapons of all adjacent allied brothers with the same poison.
// =========================================================================================

local function hookPoisonSkill( _skillPath, _itemID, _effectID, _oppositeEffectID, _effectScript, _iconOverlay )
{
	::SupportiveBros.HooksMod.hook(_skillPath, function(q) {
		q.isUsable = @(__original) function()
		{
			if (!__original()) return false;
			local actor = this.getContainer().getActor();
			return ::SupportiveBros.findChargedConsumable(actor, _itemID, this.getItem()) != null;
		}

		q.onAfterUpdate = @(__original) function( _properties )
		{
			__original(_properties);
			if (this.getContainer().hasSkill("perk.sb_poisoner"))
			{
				this.m.ActionPointCost = 2;
				this.m.FatigueCost = 5;
			}
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			if (this.getContainer().hasSkill("perk.sb_poisoner"))
			{
				ret.push({
					id = 15,
					type = "text",
					icon = "ui/icons/special.png",
					text = "[color=" + ::Const.UI.Color.PositiveValue + "]Poisoner:[/color] Additionally coats the weapons of all adjacent allies"
				});
			}

			local actor = this.getContainer().getActor();
			if (::SupportiveBros.findChargedConsumable(actor, _itemID, this.getItem()) == null)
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

		q.onUse = @() function( _user, _targetTile )
		{
			local function applyPoisonCoatTo( _actor )
			{
				_actor.getSkills().removeByID(_oppositeEffectID);
				local existing = _actor.getSkills().getSkillByID(_effectID);
				if (existing != null)
				{
					existing.resetTime();
				}
				else
				{
					_actor.getSkills().add(::new(_effectScript));
				}
			}

			applyPoisonCoatTo(_user);

			if (_user.getSkills().hasSkill("perk.sb_poisoner") && _user.isPlacedOnMap())
			{
				local myTile = _user.getTile();
				for (local i = 0; i < 6; i++)
				{
					if (!myTile.hasNextTile(i)) continue;
					local tile = myTile.getNextTile(i);
					if (!tile.IsOccupiedByActor) continue;
					local ally = tile.getEntity();
					if (ally == null || !ally.isAlive() || ally.isDying() || ally.getID() == _user.getID()) continue;
					if (!ally.isAlliedWith(_user) || ally.getFaction() != _user.getFaction()) continue;

					applyPoisonCoatTo(ally);
					this.spawnIcon(_iconOverlay, tile);
					if (!ally.isHiddenToPlayer())
					{
						::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " also coats " + ::Const.UI.getColorizedEntityName(ally) + "'s weapon in poison");
					}
				}
			}

			local poisonItem = ::SupportiveBros.findChargedConsumable(_user, _itemID, this.getItem());
			if (poisonItem != null && !poisonItem.isNull())
			{
				if (_user.isPlayerControlled() && ("SB_consumeUse" in poisonItem))
				{
					poisonItem.SB_consumeUse();
				}
				else
				{
					poisonItem.removeSelf();
				}
			}

			return true;
		}
	});
}

hookPoisonSkill(
	"scripts/skills/actives/coat_with_poison_skill",
	"accessory.poison",
	"effects.poison_coat",
	"effects.spider_poison_coat",
	"scripts/skills/effects/poison_coat_effect",
	"active_95"
);

hookPoisonSkill(
	"scripts/skills/actives/coat_with_spider_poison_skill",
	"accessory.spider_poison",
	"effects.spider_poison_coat",
	"effects.poison_coat",
	"scripts/skills/effects/spider_poison_coat_effect",
	"active_139"
);
