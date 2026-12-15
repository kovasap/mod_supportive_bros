// =========================================================================================
// Supportive Bros - Human Sprite Hook (Dark Red Eyes for Heartseeker)
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/entity/tactical/human", function(q) {
	q.onInit = @(__original) function()
	{
		__original();

		if (!this.hasSprite("SB_heartseeker_eyes"))
		{
			local eyes = this.addSprite("SB_heartseeker_eyes");
			eyes.setBrush("zombie_rage_eyes");
			eyes.Color = ::createColor("#8b0000");
			eyes.Alpha = 230;
			eyes.Visible = false;
		}
	}

	q.onFactionChanged = @(__original) function()
	{
		__original();

		if (this.hasSprite("SB_heartseeker_eyes"))
		{
			local flip = this.isAlliedWithPlayer();
			this.getSprite("SB_heartseeker_eyes").setHorizontalFlipping(flip);
		}
	}
});
