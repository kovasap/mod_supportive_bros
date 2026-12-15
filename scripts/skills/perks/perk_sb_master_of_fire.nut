this.perk_sb_master_of_fire <- ::inherit("scripts/skills/skill", {
	m = {
		InjuryThresholdMult = 0.67
	},
	function create()
	{
		this.m.ID = "perk.sb_master_of_fire";
		this.m.Name = ::Const.Strings.PerkName.SB_MasterOfFire;
		this.m.Description = ::Const.Strings.PerkDescription.SB_MasterOfFire;
		this.m.Icon = "ui/perks/perk_sb_master_of_fire.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}

	function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (::SupportiveBros.isFireSkill(_skill))
		{
			_properties.ThresholdToInflictInjuryMult *= this.m.InjuryThresholdMult;
		}
	}
});
