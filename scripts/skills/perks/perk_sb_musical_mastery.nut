this.perk_sb_musical_mastery <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.sb_musical_mastery";
		this.m.Name = ::Const.Strings.PerkName.SB_MusicalMastery;
		this.m.Description = ::Const.Strings.PerkDescription.SB_MusicalMastery;
		this.m.Icon = "ui/perks/perk_sb_musical_mastery.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}
});
