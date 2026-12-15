this.sb_heartseeker_effect <- ::inherit("scripts/skills/skill", {
	m = {
		TurnsLeft = 3,
		MeleeSkillBonus = 15
	},
	function create()
	{
		this.m.ID = "effects.sb_heartseeker";
		this.m.Name = "Heartseeker";
		this.m.Description = "Eyes darkened with crimson malice, this character strikes with uncanny lethal precision.";
		this.m.Icon = "ui/perks/perk_sb_heartseeker.png";
		this.m.IconMini = "perk_36_mini";
		this.m.Overlay = "perk_36";
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function getDescription()
	{
		return "Eyes darkened with crimson malice, this character gains heightened melee precision for [color=" + ::Const.UI.Color.PositiveValue + "]" + this.m.TurnsLeft + "[/color] more turn(s).";
	}

	function getTooltip()
	{
		return [
			{
				id = 1,
				type = "title",
				text = this.getName()
			},
			{
				id = 2,
				type = "description",
				text = this.getDescription()
			},
			{
				id = 10,
				type = "text",
				icon = "ui/icons/melee_skill.png",
				text = "[color=" + ::Const.UI.Color.PositiveValue + "]+" + this.m.MeleeSkillBonus + "[/color] Melee Skill"
			}
		];
	}

	function setDarkRedEyes( _visible )
	{
		local actor = this.getContainer().getActor();
		if (actor != null && actor.hasSprite("SB_heartseeker_eyes"))
		{
			local sprite = actor.getSprite("SB_heartseeker_eyes");
			if (sprite.Visible != _visible)
			{
				sprite.Visible = _visible;
				actor.setDirty(true);
			}
		}
	}

	function reset()
	{
		this.m.TurnsLeft = 3;
		this.setDarkRedEyes(true);
	}

	function onAdded()
	{
		this.setDarkRedEyes(true);
	}

	function onRefresh()
	{
		this.reset();
	}

	function onUpdate( _properties )
	{
		_properties.MeleeSkill += this.m.MeleeSkillBonus;
		this.setDarkRedEyes(true);
	}

	function onTurnEnd()
	{
		if (--this.m.TurnsLeft <= 0)
		{
			this.removeSelf();
		}
	}

	function onRemoved()
	{
		this.setDarkRedEyes(false);
	}

	function onCombatFinished()
	{
		this.setDarkRedEyes(false);
		this.skill.onCombatFinished();
	}
});
