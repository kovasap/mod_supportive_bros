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
			local user = this.getContainer().getActor();
			if (_targetEntity != null && user != null && _targetEntity.isAlliedWith(user))
			{
				// Friendly brothers take 50% less fire damage and suffer no burn injuries
				_properties.DamageTotalMult *= 0.5;
				_properties.ThresholdToInflictInjuryMult *= 100.0;
			}
			else
			{
				_properties.ThresholdToInflictInjuryMult *= this.m.InjuryThresholdMult;
			}
		}
	}
});
