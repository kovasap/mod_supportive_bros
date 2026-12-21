this.sb_energizing_earworm_skill <- ::inherit("scripts/skills/skill", {
	m = {
		SB_IsMusicalSkill = true,
		Radius = 4,
		FatigueReduction = 10
	},
	function create()
	{
		this.m.ID = "actives.sb_energizing_earworm";
		this.m.Name = "Energizing Earworm";
		this.m.Description = "Strum an infectious, lively melody on your lute that puts a spring in nearby brothers' step, reducing the Fatigue cost of their next ability.";
		this.m.Icon = "skills/sb_energizing_earworm.png";
		this.m.IconDisabled = "skills/sb_energizing_earworm_sw.png";
		this.m.Overlay = "status_effect_56";
		this.m.SoundOnUse = [
			"sounds/combat/hd_lute_song_02.wav",
			"sounds/combat/hd_lute_song_03.wav",
			"sounds/combat/hd_lute_song_04.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.NonTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = false;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.ActionPointCost = 6;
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
			icon = "ui/icons/fatigue.png",
			text = ::Reforged.Mod.Tooltips.parseString("All allied brothers within " + ::MSU.Text.colorPositive(radius) + " tiles gain [$ $|Skill+sb_energizing_earworm_effect], reducing the [Fatigue|Concept.Fatigue] cost of their next ability by " + ::MSU.Text.colorPositive("-" + this.m.FatigueReduction))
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
			if (ally.getID() == _user.getID()) continue;
			if (!ally.isAlive() || ally.isDying() || !ally.isPlacedOnMap() || ally.isNonCombatant()) continue;
			if (ally.getTile().getDistanceTo(myTile) > radius) continue;
			if (ally.getMoraleState() == ::Const.MoraleState.Fleeing || ally.getCurrentProperties().IsStunned) continue;

			if (!ally.getSkills().hasSkill("effects.sb_energizing_earworm"))
			{
				ally.getSkills().add(::new("scripts/skills/effects/sb_energizing_earworm_effect"));
			}
			ally.getSkills().update();
			this.spawnIcon("status_effect_56", ally.getTile());
			affectedAllies.push(ally);
		}

		::SupportiveBros.onMusicalSkillUsed(_user, this, affectedAllies, radius);
		return true;
	}
});
