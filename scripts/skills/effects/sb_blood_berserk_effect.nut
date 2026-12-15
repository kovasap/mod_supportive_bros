// Grants +4 Action Points on the actor's next turn when Share Blood triggers Berserk
// on an adjacent brother whose turn has not yet started.
this.sb_blood_berserk_effect <- ::inherit("scripts/skills/skill", {
	m = {
		BonusAP = 4
	},
	function create()
	{
		this.m.ID = "effects.sb_blood_berserk";
		this.m.Name = "Blood-Shared Berserk";
		this.m.Description = "Anointed in blood by a brother's sacrifice, this character surges into their next turn with extra Action Points.";
		this.m.Icon = "ui/perks/perk_35.png";
		this.m.IconMini = "perk_37_mini";
		this.m.Overlay = "perk_35";
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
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
				icon = "ui/icons/action_points.png",
				text = "[color=" + ::Const.UI.Color.PositiveValue + "]+" + this.m.BonusAP + "[/color] Action Points on your next turn"
			}
		];
	}

	function onUpdate( _properties )
	{
		_properties.ActionPoints += this.m.BonusAP;
	}

	function onTurnEnd()
	{
		this.removeSelf();
	}
});
