this.sb_smelling_salts_skill <- ::inherit("scripts/skills/skill", {
	m = {
		UsesMax = 2,
		UsesLeft = 2,
		UsedThisTurn = false,
		FatigueRestore = 15,
		CurableEffects = [
			"effects.stunned",
			"effects.dazed",
			"effects.staggered",
			"effects.chilled",
			"effects.rf_grave_chill",
			"effects.hd_grave_chill",
			"effects.sleeping"
		]
	},
	function create()
	{
		this.m.ID = "actives.sb_smelling_salts";
		this.m.Name = "Smelling Salts";
		this.m.Description = "Waft a sharp vial of pungent aromatic salts under an adjacent brother's nose, snapping them out of disorienting effects and restoring their wind.";
		this.m.Icon = "skills/sb_smelling_salts.png";
		this.m.IconDisabled = "skills/sb_smelling_salts_sw.png";
		this.m.Overlay = "status_effect_56";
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
		this.m.ActionPointCost = 3;
		this.m.FatigueCost = 15;
		this.m.MinRange = 1;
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
			? "from an adjacent ally (even while [Engaged in Melee|Concept.ZoneOfControl])"
			: "from an adjacent ally who is not [Engaged in Melee|Concept.ZoneOfControl]";

		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Remove [$ $|Skill+stunned_effect], [$ $|Skill+dazed_effect], [$ $|Skill+staggered_effect], [$ $|Skill+chilled_effect], and [$ $|Skill+sleeping_effect] " + targetDesc)
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/fatigue.png",
				text = ::Reforged.Mod.Tooltips.parseString("Restore " + ::MSU.Text.colorPositive(this.m.FatigueRestore) + " [Fatigue|Concept.Fatigue] to the target")
			},
			{
				id = 12,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Can be used once per turn, up to " + ::MSU.Text.colorPositive(this.m.UsesMax) + " times per battle (" + ::MSU.Text.colorPositive(this.m.UsesLeft) + " remaining)"
			}
		]);

		if (this.m.UsesLeft <= 0)
		{
			ret.push({
				id = 20,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("No uses remaining this battle")
			});
		}
		else if (this.m.UsedThisTurn)
		{
			ret.push({
				id = 20,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Already used this turn")
			});
		}

		return ret;
	}

	function isUsable()
	{
		return this.skill.isUsable() && this.m.UsesLeft > 0 && !this.m.UsedThisTurn;
	}

	function hasCurableStatus( _target )
	{
		foreach (effID in this.m.CurableEffects)
		{
			if (_target.getSkills().hasSkill(effID))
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
		if (target == null || target.getID() == user.getID())
		{
			return false;
		}

		if (!user.isAlliedWith(target) || target.getFaction() != user.getFaction())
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

		if (target.getFatigue() <= 0 && !this.hasCurableStatus(target))
		{
			return false;
		}

		return true;
	}

	function onTurnStart()
	{
		this.m.UsedThisTurn = false;
	}

	function onCombatStarted()
	{
		this.m.UsesLeft = this.m.UsesMax;
		this.m.UsedThisTurn = false;
	}

	function onCombatFinished()
	{
		this.skill.onCombatFinished();
		this.m.UsesLeft = this.m.UsesMax;
		this.m.UsedThisTurn = false;
	}

	function onUse( _user, _targetTile )
	{
		local target = _targetTile.getEntity();

		this.m.UsesLeft = ::Math.max(0, this.m.UsesLeft - 1);
		this.m.UsedThisTurn = true;

		foreach (effID in this.m.CurableEffects)
		{
			target.getSkills().removeByID(effID);
		}

		target.setFatigue(::Math.max(0, target.getFatigue() - this.m.FatigueRestore));
		target.getSkills().update();
		target.setDirty(true);
		::Tactical.TurnSequenceBar.updateEntity(target.getID());

		this.spawnIcon("status_effect_56", _targetTile);
		if (!target.isHiddenToPlayer())
		{
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " revives " + ::Const.UI.getColorizedEntityName(target) + " with Smelling Salts");
		}

		return true;
	}
});
