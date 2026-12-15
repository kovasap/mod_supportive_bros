this.sb_horn_hold_steady_skill <- ::inherit("scripts/skills/skill", {
	m = {
		SB_IsMusicalSkill = true,
		Radius = 3
	},
	function create()
	{
		this.m.ID = "actives.sb_horn_hold_steady";
		this.m.Name = "Hold Steady";
		this.m.Description = "Sound a resolute horn call, bracing all brothers within range to hold their ground.";
		this.m.Icon = "skills/hd_hold_steady_skill.png";
		this.m.IconDisabled = "skills/rf_hold_steady_skill_sw.png";
		this.m.Overlay = "rf_hold_steady_skill";
		this.m.SoundOnUse = [
			"sounds/combat/hd_hold_steady_main.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.NonTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = false;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.ActionPointCost = 7;
		this.m.FatigueCost = 30;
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

		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString("Grant [$ $|Skill+rf_hold_steady_effect] to you and all allies within " + ::MSU.Text.colorPositive(radius) + " tiles for 2 [rounds|Concept.Round]")
		});

		return ret;
	}

	function onAfterUpdate( _properties )
	{
		if (this.getContainer().hasSkill("perk.sb_musical_mastery"))
		{
			this.m.FatigueCostMult *= 0.8;
		}
	}

	function onUse( _user, _targetTile )
	{
		local myTile = _user.getTile();
		local radius = this.getEffectiveRadius();
		local affectedAllies = [];

		foreach (ally in ::Tactical.Entities.getInstancesOfFaction(_user.getFaction()))
		{
			if (!ally.isAlive() || ally.isDying() || !ally.isPlacedOnMap() || ally.isNonCombatant()) continue;
			if (ally.getTile().getDistanceTo(myTile) > radius) continue;
			if (ally.getMoraleState() == ::Const.MoraleState.Fleeing || ally.getCurrentProperties().IsStunned) continue;

			ally.getSkills().add(::new("scripts/skills/effects/rf_hold_steady_effect"));

			if (ally.getID() != _user.getID())
			{
				affectedAllies.push(ally);
			}
		}

		::Sound.play("sounds/combat/hd_hold_steady_secondary.wav", ::Const.Sound.Volume.Skill * 1.5, _user.getPos());
		::SupportiveBros.onMusicalSkillUsed(_user, this, affectedAllies, radius);
		return true;
	}
});
