this.perk_sb_poisoner <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.sb_poisoner";
		this.m.Name = ::Const.Strings.PerkName.SB_Poisoner;
		this.m.Description = ::Const.Strings.PerkDescription.SB_Poisoner;
		this.m.Icon = "ui/perks/perk_sb_poisoner.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}
});
