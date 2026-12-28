this.sb_back_from_the_brink_skill <- ::inherit("scripts/skills/skill", {
	m = {
		IsSpent = false,
		HealPctMin = 60,
		HealPctMax = 100,
		IgnoreInjuriesTurns = 3
	},
	function create()
	{
		this.m.ID = "actives.sb_back_from_the_brink";
		this.m.Name = "Stabilization";
		this.m.Description = "Rapidly stabilize yourself or an adjacent brother, restoring 60% to 100% of their maximum Hitpoints and letting them ignore all injuries for 3 turns.";
		this.m.Icon = "skills/sb_back_from_the_brink.png";
		this.m.IconDisabled = "skills/sb_back_from_the_brink_sw.png";
		this.m.Overlay = "perk_55";
		this.m.SoundOnUse = [
			"sounds/combat/drink_01.wav",
			"sounds/combat/drink_02.wav",
			"sounds/combat/drink_03.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.UtilityTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = true;
		this.m.IsTargetingActor = true;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.ActionPointCost = 5;
		this.m.FatigueCost = 15;
		this.m.MinRange = 0;
		this.m.MaxRange = 1;
		this.m.HD_UsableWhileEngagedInMelee = false;
	}

	function onAfterUpdate( _properties )
	{
		if (this.getContainer().hasSkill("perk.sb_healer"))
		{
			this.m.HD_UsableWhileEngagedInMelee = true;
		}
		else
		{
			this.m.HD_UsableWhileEngagedInMelee = false;
		}
	}

	function getTooltip()
	{
		local ret = this.skill.getDefaultUtilityTooltip();
		local isMedic = this.getContainer().hasSkill("perk.sb_healer");
		local targetDesc = isMedic
			? "to yourself or an adjacent ally (even while [Engaged in Melee|Concept.ZoneOfControl])"
			: "to yourself or an adjacent ally who is not [Engaged in Melee|Concept.ZoneOfControl]";

		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/health.png",
				text = ::Reforged.Mod.Tooltips.parseString("Restore " + ::MSU.Text.colorPositive(this.m.HealPctMin + "%") + " to " + ::MSU.Text.colorPositive(this.m.HealPctMax + "%") + " of maximum [Hitpoints|Concept.Hitpoints] " + targetDesc)
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Grant [$ $|Skill+sb_back_from_the_brink_effect], allowing the target to ignore all [Injuries|Concept.InjuryTemporary] for " + ::MSU.Text.colorPositive(this.m.IgnoreInjuriesTurns) + " turns")
			},
			{
				id = 12,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Can only be used once per battle"
			}
		]);

		if (this.m.IsSpent)
		{
			ret.push({
				id = 20,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Has already been used this battle")
			});
		}

		return ret;
	}

	function isUsable()
	{
		return this.skill.isUsable() && !this.m.IsSpent;
	}

	function hasAnyInjury( _target )
	{
		foreach (skill in _target.getSkills().m.Skills)
		{
			if (skill.isType(::Const.SkillType.TemporaryInjury) || skill.isType(::Const.SkillType.PermanentInjury))
			{
				return true;
			}
		}
		return false;
	}

	function onVerifyTarget( _originTile, _targetTile )
	{
		if (!this.skill.onVerifyTarget(_originTile, _targetTile))
		{
			return false;
		}

		local target = _targetTile.getEntity();
		local user = this.getContainer().getActor();
		if (target == null)
		{
			return false;
		}

		if (target.getID() != user.getID() && (!user.isAlliedWith(target) || target.getFaction() != user.getFaction()))
		{
			return false;
		}

		if (!target.isAlive() || target.isDying())
		{
			return false;
		}

		if (!this.getContainer().hasSkill("perk.sb_healer") && target.HD_isEngagedInMelee())
		{
			return false;
		}

		if (target.getHitpoints() >= target.getHitpointsMax() && !this.hasAnyInjury(target))
		{
			return false;
		}

		return true;
	}

	function onCombatStarted()
	{
		this.m.IsSpent = false;
	}

	function onCombatFinished()
	{
		this.skill.onCombatFinished();
		this.m.IsSpent = false;
	}

	function onUse( _user, _targetTile )
	{
		local target = _targetTile.getEntity();
		this.m.IsSpent = true;

		local missingHP = target.getHitpointsMax() - target.getHitpoints();
		local rolledHeal = ::Math.ceil(target.getHitpointsMax() * (::Math.rand(this.m.HealPctMin, this.m.HealPctMax) * 0.01));
		local healAmount = missingHP > 0 ? ::Math.min(missingHP, rolledHeal) : 0;

		if (healAmount > 0)
		{
			target.setHitpoints(::Math.min(target.getHitpointsMax(), target.getHitpoints() + healAmount));
			target.onUpdateInjuryLayer();
		}

		local existing = target.getSkills().getSkillByID("effects.sb_back_from_the_brink");
		if (existing != null)
		{
			existing.reset();
		}
		else
		{
			target.getSkills().add(::new("scripts/skills/effects/sb_back_from_the_brink_effect"));
		}

		target.getSkills().update();
		target.setDirty(true);
		::Tactical.TurnSequenceBar.updateEntity(target.getID());

		this.spawnIcon("perk_55", _targetTile);
		if (!target.isHiddenToPlayer())
		{
			local msg = target.getID() == _user.getID()
				? ::Const.UI.getColorizedEntityName(_user) + " stabilizes themselves"
				: ::Const.UI.getColorizedEntityName(_user) + " stabilizes " + ::Const.UI.getColorizedEntityName(target);
			if (healAmount > 0)
			{
				msg += " (+" + healAmount + " HP)";
			}
			::Tactical.EventLog.log(msg);
		}

		return true;
	}
});
