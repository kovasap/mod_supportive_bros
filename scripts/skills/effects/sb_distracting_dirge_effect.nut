this.sb_distracting_dirge_effect <- ::inherit("scripts/skills/skill", {
	m = {
		TurnsLeft = 2,
		MeleeSkillPenalty = -10,
		RangedSkillPenalty = -10
	},
	function create()
	{
		this.m.ID = "effects.sb_distracting_dirge";
		this.m.Name = "Distracting Dirge";
		this.m.Description = "An eerie, discordant flute dirge echoes in this character's ears, throwing off their aim and focus.";
		this.m.Icon = "skills/sb_distracting_dirge.png";
		this.m.IconMini = "status_effect_02_mini";
		this.m.Overlay = "status_effect_82";
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function getDescription()
	{
		return "An eerie, discordant flute dirge disrupts this character's aim and focus for [color=" + ::Const.UI.Color.NegativeValue + "]" + this.m.TurnsLeft + "[/color] more turn(s).";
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
				text = "[color=" + ::Const.UI.Color.NegativeValue + "]" + this.m.MeleeSkillPenalty + "[/color] Melee Skill"
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/ranged_skill.png",
				text = "[color=" + ::Const.UI.Color.NegativeValue + "]" + this.m.RangedSkillPenalty + "[/color] Ranged Skill"
			}
		];
	}

	function reset()
	{
		this.m.TurnsLeft = 2;
	}

	function onRefresh()
	{
		this.reset();
	}

	function onUpdate( _properties )
	{
		_properties.MeleeSkill += this.m.MeleeSkillPenalty;
		_properties.RangedSkill += this.m.RangedSkillPenalty;
	}

	function onTurnEnd()
	{
		if (--this.m.TurnsLeft <= 0)
		{
			this.removeSelf();
		}
	}
});
