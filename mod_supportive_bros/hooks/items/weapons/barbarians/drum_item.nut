// =========================================================================================
// Supportive Bros - Barbarian Drum Hook (Keep Drums of War + Add Hasten)
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/items/weapons/barbarians/drum_item", function(q) {
	q.m.SB_HastenSpent <- false;

	q.onEquip = @(__original) function()
	{
		__original();
		local hasten = ::new("scripts/skills/actives/sb_hasten_skill");
		hasten.setItem(this);
		this.addSkill(hasten);
	}

	q.onCombatStarted = @(__original) function()
	{
		__original();
		this.m.SB_HastenSpent = false;
	}

	q.onCombatFinished = @(__original) function()
	{
		__original();
		this.m.SB_HastenSpent = false;
	}
});
