// =========================================================================================
// Supportive Bros - Bandage Ally Skill Hook
// =========================================================================================
// 1. Misc Change: Raises base TreatableRoundWindow from 1 (Hardened) to 2 rounds.
// 2. Alchemist T1 Perk (Healer):
//    - Bandages cost only 2 AP.
//    - Cure ALL negative status effects on the target.
//    - Treat ANY temporary injury received during the current battle (no round window limit).
//    - Heal 15 Hitpoints.
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/skills/actives/bandage_ally_skill", function(q) {
	// Up from 1 in Hardened
	q.m.TreatableRoundWindow <- 2;

	q.onAfterUpdate = @(__original) function( _properties )
	{
		__original(_properties);
		if (this.getContainer().hasSkill("perk.sb_healer"))
		{
			this.m.ActionPointCost = 2;
		}
	}

	q.getTooltip = @() function()
	{
		local ret = this.skill.getDefaultUtilityTooltip();

		if (this.getContainer().hasSkill("perk.sb_healer"))
		{
			ret.extend([
				{
					id = 10,
					type = "text",
					icon = "ui/icons/health.png",
					text = ::Reforged.Mod.Tooltips.parseString("Target yourself or an ally who is not [Engaged in Melee|Concept.ZoneOfControl]. Restore " + ::MSU.Text.colorPositive("15") + " [Hitpoints|Concept.Hitpoints]")
				},
				{
					id = 11,
					type = "text",
					icon = "ui/icons/special.png",
					text = ::Reforged.Mod.Tooltips.parseString("Cure all negative [Status Effects|Concept.StatusEffect] and treat any [Injuries|Concept.InjuryTemporary] received during this battle")
				}
			]);
		}
		else
		{
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Target yourself or an ally who is not [Engaged in Melee|Concept.ZoneOfControl]. Remove [$ $|Skill+bleeding_effect] from that target and treat any [Injuries|Concept.InjuryTemporary] received within the last " + ::MSU.Text.colorPositive(this.m.TreatableRoundWindow) + " rounds")
			});
		}

		return ret;
	}

	q.HD_hasTreatableEffects = @() function( _target )
	{
		local isHealer = this.getContainer().hasSkill("perk.sb_healer");

		if (isHealer && _target.getHitpoints() < _target.getHitpointsMax())
		{
			return true;
		}

		foreach (skill in _target.getSkills().m.Skills)
		{
			if (skill.getID() == "effects.bleeding")
			{
				return true;
			}

			if (isHealer && ::SupportiveBros.isHealableNegativeStatus(skill))
			{
				return true;
			}

			if (skill.isType(::Const.SkillType.TemporaryInjury) && skill.isFresh() && !skill.isTreated())
			{
				if (isHealer)
				{
					return true;
				}

				local roundsSinceAdded = ::Tactical.TurnSequenceBar.getCurrentRound() - skill.m.RoundAdded;
				if (roundsSinceAdded <= this.m.TreatableRoundWindow)
				{
					return true;
				}
			}
		}

		return false;
	}

	q.onUse = @() function( _user, _targetTile )
	{
		this.spawnIcon("perk_55", _targetTile);

		local isHealer = _user.getSkills().hasSkill("perk.sb_healer");
		local target = _targetTile.getEntity();

		foreach (skill in target.getSkills().m.Skills)
		{
			if (skill.getID() == "effects.bleeding" || (isHealer && ::SupportiveBros.isHealableNegativeStatus(skill)))
			{
				skill.removeSelf();
			}
			else if (skill.isType(::Const.SkillType.TemporaryInjury) && skill.isFresh() && !skill.isTreated())
			{
				local roundsSinceAdded = ::Tactical.TurnSequenceBar.getCurrentRound() - skill.m.RoundAdded;
				if (isHealer || roundsSinceAdded <= this.m.TreatableRoundWindow)
				{
					skill.setTreated(true);
					::World.Statistics.getFlags().increment("InjuriesTreatedWithBandage");
				}
			}
		}

		if (isHealer)
		{
			local healAmount = ::Math.min(15, target.getHitpointsMax() - target.getHitpoints());
			if (healAmount > 0)
			{
				target.setHitpoints(target.getHitpoints() + healAmount);
				target.onUpdateInjuryLayer();
				if (!target.isHiddenToPlayer())
				{
					::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " heals " + ::Const.UI.getColorizedEntityName(target) + " for " + healAmount + " hitpoints");
				}
			}
		}

		target.getSkills().update();

		if (!::MSU.isNull(this.getItem()))
		{
			this.getItem().removeSelf();
		}

		this.updateAchievement("FirstAid", 1, 1);
		return true;
	}
});
