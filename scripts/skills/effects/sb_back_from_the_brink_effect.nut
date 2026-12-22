this.sb_back_from_the_brink_effect <- ::inherit("scripts/skills/skill", {
	m = {
		TurnsLeft = 3
	},
	function create()
	{
		this.m.ID = "effects.sb_back_from_the_brink";
		this.m.Name = "Back from the Brink";
		this.m.Description = "Pulled back from death's door by potent alchemical restoratives, this character completely ignores the effects of all injuries.";
		this.m.Icon = "skills/sb_back_from_the_brink.png";
		this.m.IconMini = "perk_37_mini";
		this.m.Overlay = "perk_55";
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function getDescription()
	{
		return "Pulled back from death's door by potent alchemical restoratives, this character ignores the effects of all injuries for [color=" + ::Const.UI.Color.PositiveValue + "]" + this.m.TurnsLeft + "[/color] more turn(s).";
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
				icon = "ui/icons/special.png",
				text = "Not affected by any [color=" + ::Const.UI.Color.PositiveValue + "]Temporary[/color] or [color=" + ::Const.UI.Color.PositiveValue + "]Permanent Injuries[/color]"
			}
		];
	}

	function reset()
	{
		this.m.TurnsLeft = 3;
	}

	function onRefresh()
	{
		this.reset();
	}

	function onUpdate( _properties )
	{
		_properties.IsAffectedByInjuries = false;
	}

	function onTurnEnd()
	{
		if (--this.m.TurnsLeft <= 0)
		{
			this.removeSelf();
		}
	}
});
