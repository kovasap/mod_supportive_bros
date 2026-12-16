// =========================================================================================
// Supportive Bros - Actor Hook (Attach Menaced Aura Receiver)
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/entity/tactical/actor", function(q) {
	q.onInit = @(__original) function()
	{
		__original();

		if (!this.m.Skills.hasSkill("effects.sb_menaced"))
		{
			this.m.Skills.add(::new("scripts/skills/effects/sb_menaced_effect"));
		}
	}
});
