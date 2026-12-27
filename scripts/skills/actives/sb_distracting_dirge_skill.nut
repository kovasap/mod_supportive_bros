this.sb_distracting_dirge_skill <- ::inherit("scripts/skills/skill", {
	m = {
		SB_IsMusicalSkill = true,
		Radius = 4,
		Duration = 2,
		SkillPenalty = -10
	},
	function create()
	{
		this.m.ID = "actives.sb_distracting_dirge";
		this.m.Name = "Distracting Dirge";
		this.m.Description = "Play an eerie, discordant dirge on your flute that unsettles all enemies within earshot, lowering their Melee Skill and Ranged Skill.";
		this.m.Icon = "skills/sb_distracting_dirge.png";
		this.m.IconDisabled = "skills/sb_distracting_dirge_sw.png";
		this.m.Overlay = "status_effect_82";
		this.m.SoundOnUse = [
			"sounds/combat/sb_flute_dirge_01.wav",
			"sounds/combat/sb_flute_dirge_02.wav",
			"sounds/combat/sb_flute_dirge_03.wav"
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
		this.m.FatigueCost = 20;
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
			icon = "ui/icons/melee_skill.png",
			text = ::Reforged.Mod.Tooltips.parseString("All enemies within " + ::MSU.Text.colorPositive(radius) + " tiles suffer [$ $|Skill+sb_distracting_dirge_effect] (" + ::MSU.Text.colorNegative(this.m.SkillPenalty) + " [$ $|Concept.MeleeSkill] and " + ::MSU.Text.colorNegative(this.m.SkillPenalty) + " [$ $|Concept.RangeSkill]) for " + ::MSU.Text.colorPositive(this.m.Duration) + " turns")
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

		foreach (actor in ::Tactical.Entities.getAllInstancesAsArray())
		{
			if (actor == null || !actor.isAlive() || actor.isDying() || !actor.isPlacedOnMap()) continue;
			if (actor.isAlliedWith(_user)) continue;
			if (actor.getTile().getDistanceTo(myTile) > radius) continue;

			local existing = actor.getSkills().getSkillByID("effects.sb_distracting_dirge");
			if (existing != null)
			{
				existing.reset();
			}
			else
			{
				actor.getSkills().add(::new("scripts/skills/effects/sb_distracting_dirge_effect"));
			}
			actor.getSkills().update();
			this.spawnIcon("status_effect_82", actor.getTile());
		}

		::SupportiveBros.onMusicalSkillUsed(_user, this, [], radius);
		return true;
	}
});
