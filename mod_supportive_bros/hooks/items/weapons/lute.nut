// =========================================================================================
// Supportive Bros - Lute Hook (Add Energizing Earworm)
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/items/weapons/lute", function(q) {
	q.onEquip = @(__original) function()
	{
		__original();
		this.addSkill(::new("scripts/skills/actives/sb_energizing_earworm_skill"));
	}
});
