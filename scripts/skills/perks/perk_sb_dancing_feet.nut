this.perk_sb_dancing_feet <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.sb_dancing_feet";
		this.m.Name = ::Const.Strings.PerkName.SB_DancingFeet;
		this.m.Description = ::Const.Strings.PerkDescription.SB_DancingFeet;
		this.m.Icon = "ui/perks/perk_sb_dancing_feet.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}
});
