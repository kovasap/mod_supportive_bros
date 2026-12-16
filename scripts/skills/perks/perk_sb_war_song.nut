this.perk_sb_war_song <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.sb_war_song";
		this.m.Name = ::Const.Strings.PerkName.SB_WarSong;
		this.m.Description = ::Const.Strings.PerkDescription.SB_WarSong;
		this.m.Icon = "ui/perks/perk_sb_war_song.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}
});
