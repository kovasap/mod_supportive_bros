this.sb_war_song_effect <- ::inherit("scripts/skills/skill", {
	m = {
		TurnsLeft = 2,
		MeleeSkillBonus = 15
	},
	function create()
	{
		this.m.ID = "effects.sb_war_song";
		this.m.Name = "War Song";
		this.m.Description = "The rhythm of battle still rings in this character's ears, sharpening their melee strikes.";
		this.m.Icon = "ui/perks/perk_sb_war_song.png";
		this.m.IconMini = "perk_36_mini";
		this.m.Overlay = "status_effect_56";
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function getDescription()
	{
		return "The rhythm of battle sharpens this character's melee strikes for [color=" + ::Const.UI.Color.PositiveValue + "]" + this.m.TurnsLeft + "[/color] more turn(s).";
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
		_properties.MeleeSkill += this.m.MeleeSkillBonus;
	}

	function onTurnEnd()
	{
		if (--this.m.TurnsLeft <= 0)
		{
			this.removeSelf();
		}
	}
});
