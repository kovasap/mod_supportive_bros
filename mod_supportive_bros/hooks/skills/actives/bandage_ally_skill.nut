// =========================================================================================
// Supportive Bros - Bandage Ally Skill Hook
// =========================================================================================
// 1. Misc Change: Raises base TreatableRoundWindow from 1 (Hardened) to 2 rounds.
// 2. Alchemist T1 Perk (Battle Medic — perk.sb_healer):
//    - Bandages cost only 2 AP.
//    - Can be applied on brothers (and by a Battle Medic) who are Engaged in Melee.
//    - Restore 15 Hitpoints.
//    - Cure Bleeding, Poison (Goblin & Spider), and Acid (Acid & Lindwurm Acid) effects.
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/skills/actives/bandage_ally_skill", function(q) {
	// Up from 1 in Hardened
	q.m.TreatableRoundWindow = 2;

	q.onAfterUpdate = @(__original) function( _properties )
	{
		__original(_properties);
		if (this.getContainer().hasSkill("perk.sb_healer"))
		{
			this.m.ActionPointCost = 2;
			this.m.HD_UsableWhileEngagedInMelee = true;
		}
		else
		{
			this.m.HD_UsableWhileEngagedInMelee = false;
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
					text = ::Reforged.Mod.Tooltips.parseString("Target yourself or an adjacent ally (even while [Engaged in Melee|Concept.ZoneOfControl]) to restore " + ::MSU.Text.colorPositive("15") + " [Hitpoints|Concept.Hitpoints]")
				},
				{
					id = 11,
					type = "text",
					icon = "ui/icons/special.png",
					text = ::Reforged.Mod.Tooltips.parseString("Cure [$ $|Skill+bleeding_effect], Poison, and Acid effects, and treat any [Injuries|Concept.InjuryTemporary] received within the last " + ::MSU.Text.colorPositive(this.m.TreatableRoundWindow) + " rounds")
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

	q.onVerifyTarget = @() function( _originTile, _targetTile )
	{
		if (!this.skill.onVerifyTarget(_originTile, _targetTile)) return false;

		local target = _targetTile.getEntity();
		if (!this.getContainer().getActor().isAlliedWith(target)) return false;
		if (!this.getContainer().hasSkill("perk.sb_healer") && target.HD_isEngagedInMelee()) return false;
		if (!this.HD_hasTreatableEffects(target)) return false;

		return true;
	}

	q.HD_hasTreatableEffects = @() function( _target )
	{
		local isMedic = this.getContainer().hasSkill("perk.sb_healer");

		if (isMedic && _target.getHitpoints() < _target.getHitpointsMax())
		{
			return true;
		}

		foreach (skill in _target.getSkills().m.Skills)
		{
			if (skill.getID() == "effects.bleeding")
			{
				return true;
			}

			if (isMedic && ::SupportiveBros.isBattleMedicCurable(skill))
			{
				return true;
			}

			if (skill.isType(::Const.SkillType.TemporaryInjury) && skill.isFresh() && !skill.isTreated())
			{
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

		local isMedic = _user.getSkills().hasSkill("perk.sb_healer");
		local target = _targetTile.getEntity();

		foreach (skill in target.getSkills().m.Skills)
		{
			if (skill.getID() == "effects.bleeding" || (isMedic && ::SupportiveBros.isBattleMedicCurable(skill)))
			{
				skill.removeSelf();
			}
			else if (skill.isType(::Const.SkillType.TemporaryInjury) && skill.isFresh() && !skill.isTreated())
			{
				local roundsSinceAdded = ::Tactical.TurnSequenceBar.getCurrentRound() - skill.m.RoundAdded;
				if (roundsSinceAdded <= this.m.TreatableRoundWindow)
				{
					skill.setTreated(true);
					::World.Statistics.getFlags().increment("InjuriesTreatedWithBandage");
				}
			}
		}

		if (isMedic)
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
