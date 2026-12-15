this.perk_sb_deranged_yell <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.sb_deranged_yell";
		this.m.Name = ::Const.Strings.PerkName.SB_DerangedYell;
		this.m.Description = ::Const.Strings.PerkDescription.SB_DerangedYell;
		this.m.Icon = "ui/perks/perk_sb_deranged_yell.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}

	function onAdded()
	{
		if (!this.m.Container.hasSkill("actives.sb_deranged_yell"))
		{
			this.m.Container.add(::new("scripts/skills/actives/sb_deranged_yell_skill"));
		}
	}

	function onRemoved()
	{
		this.m.Container.removeByID("actives.sb_deranged_yell");
	}
});
