this.perk_sb_healer <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.sb_healer";
		this.m.Name = ::Const.Strings.PerkName.SB_Healer;
		this.m.Description = ::Const.Strings.PerkDescription.SB_Healer;
		this.m.Icon = "ui/perks/perk_sb_healer.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}
});
