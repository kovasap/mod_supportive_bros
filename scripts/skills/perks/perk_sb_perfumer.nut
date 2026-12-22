this.perk_sb_perfumer <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.sb_perfumer";
		this.m.Name = ::Const.Strings.PerkName.SB_Perfumer;
		this.m.Description = ::Const.Strings.PerkDescription.SB_Perfumer;
		this.m.Icon = "ui/perks/perk_sb_perfumer.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}

	function onAdded()
	{
		if (!this.m.Container.hasSkill("actives.sb_smelling_salts"))
		{
			this.m.Container.add(::new("scripts/skills/actives/sb_smelling_salts_skill"));
		}
	}

	function onRemoved()
	{
		this.m.Container.removeByID("actives.sb_smelling_salts");
	}
});
