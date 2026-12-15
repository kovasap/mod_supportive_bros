this.sb_horn_onslaught_skill <- ::inherit("scripts/skills/skill", {
	m = {
		SB_IsMusicalSkill = true,
		Radius = 3
	},
	function create()
	{
		this.m.ID = "actives.sb_horn_onslaught";
		this.m.Name = "Onslaught";
		this.m.Description = "Sound a fierce charging call on your war horn, driving all brothers within range into an onslaught.";
		this.m.Icon = "skills/hd_onslaught_skill.png";
		this.m.IconDisabled = "skills/rf_onslaught_skill_sw.png";
		this.m.Overlay = "rf_onslaught_skill";
		this.m.SoundOnUse = [
			"sounds/enemy_sighted_02.wav"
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
			text = ::Reforged.Mod.Tooltips.parseString("Grant [$ $|Skill+rf_onslaught_effect] to you and all allies within " + ::MSU.Text.colorPositive(radius) + " tiles for 2 [rounds|Concept.Round]")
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

			ally.getSkills().add(::new("scripts/skills/effects/rf_onslaught_effect"));

			if (ally.getID() != _user.getID())
			{
				affectedAllies.push(ally);
			}
		}

		::SupportiveBros.onMusicalSkillUsed(_user, this, affectedAllies, radius);
		return true;
	}
});
