// =========================================================================================
// Supportive Bros - FirstWorldInit Perk Description Adjustments
// =========================================================================================

local menacingDesc = ::Reforged.Mod.Tooltips.parseString(::UPD.getDescription({
	Fluff = "Your appearance gives your enemies a bit of doubt!",
	Effects = [{
		Type = ::UPD.EffectType.Passive,
		Description = [
			"Gain " + ::MSU.Text.colorPositive("+10") + " [$ $|Concept.Threat]",
			"Adjacent enemies whose [Morale|Concept.Morale] is below Steady suffer " + ::MSU.Text.colorNegative("-15") + " [$ $|Concept.MeleeSkill]"
		]
	}]
}));

::UPD.setDescription("perk.rf_menacing", "RF_Menacing", menacingDesc);

// Mirror Hardened 1.28.0's FirstWorldInit refresh so any bro loaded before FirstWorldInit
// who already has perk.rf_menacing immediately displays our updated tooltip.
if ("World" in ::getroottable() && ::World != null && ::World.getPlayerRoster() != null)
{
	foreach (bro in ::World.getPlayerRoster().getAll())
	{
		local skill = bro.getSkills().getSkillByID("perk.rf_menacing");
		if (skill != null)
		{
			skill.m.Description = menacingDesc;
			skill.setBaseValue("Description", menacingDesc);
		}
	}
}
