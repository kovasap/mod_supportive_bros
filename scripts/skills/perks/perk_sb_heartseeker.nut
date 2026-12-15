this.perk_sb_heartseeker <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.sb_heartseeker";
		this.m.Name = ::Const.Strings.PerkName.SB_Heartseeker;
		this.m.Description = ::Const.Strings.PerkDescription.SB_Heartseeker;
		this.m.Icon = "ui/perks/perk_sb_heartseeker.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}

	function onTargetKilled( _targetEntity, _skill )
	{
		local actor = this.getContainer().getActor();
		if (_targetEntity == null || _targetEntity.isAlliedWith(actor))
		{
			return;
		}

		local existing = this.getContainer().getSkillByID("effects.sb_heartseeker");
		if (existing != null)
		{
			existing.reset();
		}
		else
		{
			this.getContainer().add(::new("scripts/skills/effects/sb_heartseeker_effect"));
		}
	}
});
