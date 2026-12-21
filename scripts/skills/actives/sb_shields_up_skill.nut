this.sb_shields_up_skill <- ::inherit("scripts/skills/skill", {
	m = {
		FatigueBuild = 15
	},
	function create()
	{
		this.m.ID = "actives.sb_shields_up";
		this.m.Name = "Shields Up!";
		this.m.Description = "Signal the battle line to lock shields! Every brother with the Shieldwall skill immediately raises a Shieldwall and builds Fatigue.";
		this.m.Icon = "skills/sb_shields_up.png";
		this.m.IconDisabled = "skills/sb_shields_up_sw.png";
		this.m.Overlay = "active_15";
		this.m.SoundOnUse = [
			"sounds/combat/rally_the_troops_01.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.NonTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = false;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.ActionPointCost = 4;
		this.m.FatigueCost = 20;
	}

	function getTooltip()
	{
		local ret = this.skill.getDefaultUtilityTooltip();

		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/melee_defense.png",
			text = ::Reforged.Mod.Tooltips.parseString("All allied brothers who have the [$ $|Skill+shieldwall] skill immediately activate [$ $|Skill+shieldwall_effect] and build " + ::MSU.Text.colorNegative(this.m.FatigueBuild) + " [Fatigue|Concept.Fatigue]")
		});

		return ret;
	}

	function isUsable()
	{
		return this.skill.isUsable() && this.getContainer().getActor().isArmedWithShield();
	}

	function onUse( _user, _targetTile )
	{
		foreach (ally in ::Tactical.Entities.getInstancesOfFaction(_user.getFaction()))
		{
			if (!ally.isAlive() || ally.isDying() || !ally.isPlacedOnMap() || ally.isNonCombatant()) continue;
			if (ally.getMoraleState() == ::Const.MoraleState.Fleeing || ally.getCurrentProperties().IsStunned) continue;
			if (!ally.isArmedWithShield()) continue;
			if (!ally.getSkills().hasSkill("actives.shieldwall")) continue;
			if (ally.getSkills().hasSkill("effects.shieldwall")) continue;

			local swSkill = ally.getSkills().getSkillByID("actives.shieldwall");
			ally.getSkills().add(::new("scripts/skills/effects/shieldwall_effect"));
			ally.setFatigue(::Math.min(ally.getFatigueMax(), ally.getFatigue() + this.m.FatigueBuild));

			if (swSkill != null && swSkill.m.SoundOnUse.len() > 0)
			{
				::Sound.play(swSkill.m.SoundOnUse[::Math.rand(0, swSkill.m.SoundOnUse.len() - 1)], ::Const.Sound.Volume.Skill * swSkill.m.SoundVolume, ally.getPos());
			}

			this.spawnIcon("active_15", ally.getTile());
			if (!ally.isHiddenToPlayer())
			{
				::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(ally) + " raises Shieldwall on " + ::Const.UI.getColorizedEntityName(_user) + "'s command");
			}
		}

		return true;
	}
});
