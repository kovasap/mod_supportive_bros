// Hidden passive attached to the Player Banner so each combat starts in Resolute posture.
// Once switched during combat, postures persist as pure toggles until switched again.
this.sb_banner_posture_tracker <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "special.sb_banner_posture_tracker";
		this.m.Name = "";
		this.m.Description = "";
		this.m.Icon = "";
		this.m.Type = ::Const.SkillType.Special;
		this.m.Order = ::Const.SkillOrder.VeryLast;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = true;
		this.m.IsSerialized = false;
	}

	function onCombatStarted()
	{
		local item = this.getItem();
		if (item != null && !item.isNull())
		{
			item.SB_setPosture(::SupportiveBros.BannerPosture.Resolute);
		}
	}

	function onCombatFinished()
	{
		local item = this.getItem();
		if (item != null && !item.isNull())
		{
			item.m.SB_Posture = ::SupportiveBros.BannerPosture.Resolute;
		}
	}
});
