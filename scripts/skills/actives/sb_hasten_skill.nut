this.sb_hasten_skill <- ::inherit("scripts/skills/skill", {
	m = {
		SB_IsMusicalSkill = true,
		Radius = 3,
		FatigueBuild = 15,
		IsSpent = false
	},
	function create()
	{
		this.m.ID = "actives.sb_hasten";
		this.m.Name = "Hasten";
		this.m.Description = "Beat a furious war rhythm that drives nearby brothers into an adrenaline-fueled charge next round.";
		this.m.Icon = "skills/sb_hasten.png";
		this.m.IconDisabled = "skills/sb_hasten_sw.png";
		this.m.Overlay = "active_163";
		this.m.SoundOnUse = [
			"sounds/enemies/dlc4/wardrums_01.wav",
			"sounds/enemies/dlc4/wardrums_02.wav",
			"sounds/enemies/dlc4/wardrums_03.wav"
		];
		this.m.SoundVolume = 1.5;
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.NonTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = false;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.ActionPointCost = 9;
		this.m.FatigueCost = 50;
		this.m.HD_UsableWhileEngagedInMelee = false;
	}

	function getEffectiveRadius()
	{
		return this.m.Radius + ::SupportiveBros.getMusicalRadiusBonus(this.getContainer().getActor());
	}

	function getTooltip()
	{
		local ret = this.skill.getDefaultUtilityTooltip();
		local radius = this.getEffectiveRadius();

		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/initiative.png",
				text = ::Reforged.Mod.Tooltips.parseString("Grant [$ $|Skill+adrenaline_effect] to all allied brothers within " + ::MSU.Text.colorPositive(radius) + " tiles and build " + ::MSU.Text.colorNegative(this.m.FatigueBuild) + " [Fatigue|Concept.Fatigue] on them")
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Can only be used once per combat"
			}
		]);

		if (this.isSpent())
		{
			ret.push({
				id = 20,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Has already been used this combat")
			});
		}

		return ret;
	}

	function isSpent()
	{
		if (this.m.IsSpent) return true;
		local item = this.getItem();
		if (item != null && !item.isNull() && ("SB_HastenSpent" in item.m) && item.m.SB_HastenSpent)
		{
			return true;
		}
		return false;
	}

	function isUsable()
	{
		return this.skill.isUsable() && !this.isSpent();
	}

	function onAfterUpdate( _properties )
	{
		if (this.getContainer().hasSkill("perk.sb_musical_mastery"))
		{
			this.m.FatigueCostMult *= 0.8;
		}
	}

	function onCombatStarted()
	{
		this.m.IsSpent = false;
		local item = this.getItem();
		if (item != null && !item.isNull() && ("SB_HastenSpent" in item.m))
		{
			item.m.SB_HastenSpent = false;
		}
	}

	function onCombatFinished()
	{
		this.skill.onCombatFinished();
		this.m.IsSpent = false;
		local item = this.getItem();
		if (item != null && !item.isNull() && ("SB_HastenSpent" in item.m))
		{
			item.m.SB_HastenSpent = false;
		}
	}

	function onUse( _user, _targetTile )
	{
		this.m.IsSpent = true;
		local item = this.getItem();
		if (item != null && !item.isNull())
		{
			item.m.SB_HastenSpent <- true;
		}

		local myTile = _user.getTile();
		local radius = this.getEffectiveRadius();
		local affectedAllies = [];

		foreach (ally in ::Tactical.Entities.getInstancesOfFaction(_user.getFaction()))
		{
			if (!ally.isAlive() || ally.isDying() || !ally.isPlacedOnMap() || ally.isNonCombatant()) continue;
			if (ally.getTile().getDistanceTo(myTile) > radius) continue;
			if (ally.getMoraleState() == ::Const.MoraleState.Fleeing || ally.getCurrentProperties().IsStunned) continue;

			local effect = ::new("scripts/skills/effects/adrenaline_effect");
			if (ally.getID() != _user.getID() && !ally.isTurnStarted() && !ally.isTurnDone())
			{
				effect.m.TurnsLeft++;
			}
			ally.getSkills().add(effect);
			ally.setFatigue(::Math.min(ally.getFatigueMax(), ally.getFatigue() + this.m.FatigueBuild));
			this.spawnIcon("perk_37", ally.getTile());

			if (ally.getID() != _user.getID())
			{
				affectedAllies.push(ally);
			}
		}

		::SupportiveBros.onMusicalSkillUsed(_user, this, affectedAllies, radius);
		return true;
	}
});
