// =========================================================================================
// Supportive Bros - FirstWorldInit Perk Description Adjustments
// =========================================================================================

::UPD.setDescription(
	"perk.rf_menacing",
	"RF_Menacing",
	::Reforged.Mod.Tooltips.parseString(::UPD.getDescription({
		Fluff = "Your appearance gives your enemies a bit of doubt!",
		Effects = [{
			Type = ::UPD.EffectType.Passive,
			Description = [
				"Gain " + ::MSU.Text.colorPositive("+10") + " [$ $|Concept.Threat]",
				"Adjacent enemies whose [Morale|Concept.Morale] is below Steady suffer " + ::MSU.Text.colorNegative("-15") + " [$ $|Concept.MeleeSkill]"
			]
		}]
	}))
);
