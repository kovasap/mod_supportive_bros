// =========================================================================================
// Supportive Bros - Battle Standard Effect Hook (Banner Posture System)
// =========================================================================================
// - Resolute (default at round start): vanilla +10% Resolve bonus from nearby banners in
//   Resolute posture.
// - Aggressive: brothers in banner AoE (4 tiles) roll 2 positive morale checks whenever
//   hitting an enemy; if both pass, they go up a morale state.
// - Defensive: brothers in banner AoE (4 tiles) roll 2 positive morale checks whenever
//   being missed by an attack; if both pass, they go up a morale state.
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/skills/effects/battle_standard_effect", function(q) {
	q.m.SB_HasAggressive <- false;
	q.m.SB_HasDefensive <- false;

	q.SB_scanBanners <- function( _properties )
	{
		local result = {
			ResolveBonus = 0,
			HasAggressive = false,
			HasDefensive = false
		};

		local actor = this.getContainer().getActor();
		if (!actor.isPlacedOnMap() || (("State" in ::Tactical) && ::Tactical.State.isBattleEnded()))
		{
			return result;
		}

		local myTile = actor.getTile();
		local allies = ::Tactical.Entities.getInstancesOfFaction(actor.getFaction());
		local bestBravery = 0;

		foreach (ally in allies)
		{
			if (!ally.isAlive() || ally.isDying() || !ally.isPlacedOnMap()) continue;
			if (ally.getTile().getDistanceTo(myTile) > 4) continue;

			local mainhand = ally.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
			if (mainhand == null || mainhand.getID() != "weapon.player_banner") continue;

			local posture = ("SB_getPosture" in mainhand) ? mainhand.SB_getPosture() : ::SupportiveBros.BannerPosture.Resolute;

			if (posture == ::SupportiveBros.BannerPosture.Resolute)
			{
				if (ally.getID() != actor.getID() && _properties != null)
				{
					if (_properties.Bravery * _properties.BraveryMult < ally.getBravery() && ally.getBravery() > bestBravery)
					{
						bestBravery = ally.getBravery();
					}
				}
			}
			else if (posture == ::SupportiveBros.BannerPosture.Aggressive)
			{
				result.HasAggressive = true;
			}
			else if (posture == ::SupportiveBros.BannerPosture.Defensive)
			{
				result.HasDefensive = true;
			}
		}

		if (bestBravery != 0 && _properties != null)
		{
			result.ResolveBonus = ::Math.min(bestBravery * 0.1, bestBravery - _properties.Bravery * _properties.BraveryMult);
		}

		return result;
	}

	q.getBonus = @() function( _properties )
	{
		return this.SB_scanBanners(_properties).ResolveBonus;
	}

	q.getTooltip = @() function()
	{
		local ret = [
			{
				id = 1,
				type = "title",
				text = this.getName()
			},
			{
				id = 2,
				type = "description",
				text = this.getDescription()
			}
		];

		if (this.m.Difference > 0)
		{
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/bravery.png",
				text = "[color=" + ::Const.UI.Color.PositiveValue + "]+" + ::Math.floor(this.m.Difference) + "[/color] Resolve (Resolute Posture)"
			});
		}

		if (this.m.SB_HasAggressive)
		{
			ret.push({
				id = 11,
				type = "text",
				icon = "ui/icons/morale.png",
				text = "Aggressive Posture: Roll [color=" + ::Const.UI.Color.PositiveValue + "]2[/color] positive morale checks whenever hitting an enemy; if both pass, go up a morale state"
			});
		}

		if (this.m.SB_HasDefensive)
		{
			ret.push({
				id = 12,
				type = "text",
				icon = "ui/icons/morale.png",
				text = "Defensive Posture: Roll [color=" + ::Const.UI.Color.PositiveValue + "]2[/color] positive morale checks whenever being missed by an attack; if both pass, go up a morale state"
			});
		}

		return ret;
	}

	q.onAfterUpdate = @() function( _properties )
	{
		local scan = this.SB_scanBanners(_properties);
		this.m.Difference = scan.ResolveBonus;
		this.m.SB_HasAggressive = scan.HasAggressive;
		this.m.SB_HasDefensive = scan.HasDefensive;

		if (scan.ResolveBonus != 0)
		{
			_properties.Bravery += scan.ResolveBonus;
		}

		this.m.IsHidden = (scan.ResolveBonus == 0 && !scan.HasAggressive && !scan.HasDefensive);
	}

	q.onTargetHit = @(__original) function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		__original(_skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor);

		if (_targetEntity == null) return;
		local actor = this.getContainer().getActor();
		if (actor == null || !actor.isAlive() || actor.isAlliedWith(_targetEntity)) return;

		if (this.SB_scanBanners(null).HasAggressive)
		{
			::SupportiveBros.rollDoublePositiveMoraleCheck(actor);
		}
	}

	q.onMissed = @(__original) function( _attacker, _skill )
	{
		__original(_attacker, _skill);

		local actor = this.getContainer().getActor();
		if (actor == null || !actor.isAlive()) return;
		if (_attacker != null && actor.isAlliedWith(_attacker)) return;

		if (this.SB_scanBanners(null).HasDefensive)
		{
			::SupportiveBros.rollDoublePositiveMoraleCheck(actor);
		}
	}

	q.onCombatFinished = @(__original) function()
	{
		__original();
		this.m.SB_HasAggressive = false;
		this.m.SB_HasDefensive = false;
	}
});
