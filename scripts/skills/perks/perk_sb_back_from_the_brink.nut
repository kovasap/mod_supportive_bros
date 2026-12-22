this.perk_sb_back_from_the_brink <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.sb_back_from_the_brink";
		this.m.Name = ::Const.Strings.PerkName.SB_BackFromTheBrink;
		this.m.Description = ::Const.Strings.PerkDescription.SB_BackFromTheBrink;
		this.m.Icon = "ui/perks/perk_sb_back_from_the_brink.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}

	function onAdded()
	{
		if (!this.m.Container.hasSkill("actives.sb_back_from_the_brink"))
		{
			this.m.Container.add(::new("scripts/skills/actives/sb_back_from_the_brink_skill"));
		}
	}

	function onRemoved()
	{
		this.m.Container.removeByID("actives.sb_back_from_the_brink");
	}
});
