// =========================================================================================
// Supportive Bros - Perk Names & Descriptions
// =========================================================================================

local newPerks = [
	// -------------------------------------------------------------------------------------
	// Alchemist Perk Group
	// -------------------------------------------------------------------------------------
	{
		Key = "SB_Healer",
		Name = "Healer",
		Description = ::UPD.getDescription({
			Fluff = "A steady hand, clean linen, and the right salve can pull a brother back from the brink.",
			Effects = [
				{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"[$ $|Skill+bandage_ally_skill] costs only " + ::MSU.Text.colorPositive("2") + " [Action Points|Concept.ActionPoints]",
						"[$ $|Skill+bandage_ally_skill] heals " + ::MSU.Text.colorPositive("15") + " [Hitpoints|Concept.Hitpoints] and cures all negative [Status Effects|Concept.StatusEffect]",
						"[$ $|Skill+bandage_ally_skill] can treat any [Injury|Concept.InjuryTemporary] received during the current battle, regardless of when it was inflicted"
					]
				}
			]
		})
	},
	{
		Key = "SB_Poisoner",
		Name = "Poisoner",
		Description = ::UPD.getDescription({
			Fluff = "One vial is enough for the whole line when you know how to stretch every drop.",
			Effects = [
				{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Applying any poison item costs only " + ::MSU.Text.colorPositive("2") + " [Action Points|Concept.ActionPoints] and " + ::MSU.Text.colorPositive("5") + " [Fatigue|Concept.Fatigue]",
						"Using a poison item additionally coats the weapons of all adjacent allies with the same poison"
					]
				}
			]
		})
	},
	{
		Key = "SB_MasterOfFire",
		Name = "Master of Fire",
		Description = ::UPD.getDescription({
			Fluff = "Pitch, brimstone, and oil bend to your craft — your flames cling and sear to the bone.",
			Effects = [
				{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"All fire effects applied by this character have " + ::MSU.Text.colorPositive("triple") + " duration, including burning tiles",
						"Fire damage dealt by this character has a " + ::MSU.Text.colorPositive("33%") + " lower threshold to inflict [Injuries|Concept.InjuryTemporary]"
					]
				}
			]
		})
	},

	// -------------------------------------------------------------------------------------
	// Musician Perk Group
	// -------------------------------------------------------------------------------------
	{
		Key = "SB_DancingFeet",
		Name = "Dancing Feet",
		Description = ::UPD.getDescription({
			Fluff = "Never stand still while the tune is playing.",
			Effects = [
				{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Using any musical instrument skill restores " + ::MSU.Text.colorPositive("3") + " [Action Points|Concept.ActionPoints]"
					]
				}
			]
		})
	},
	{
		Key = "SB_WarSong",
		Name = "War Song",
		Description = ::UPD.getDescription({
			Fluff = "The same rhythm that lifts your brothers guides your blade straight to the mark.",
			Effects = [
				{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"After using any musical instrument skill, gain " + ::MSU.Text.colorPositive("+15") + " [$ $|Concept.MeleeSkill] for " + ::MSU.Text.colorPositive("2") + " turns"
					]
				}
			]
		})
	},
	{
		Key = "SB_MusicalMastery",
		Name = "Musical Mastery",
		Description = ::UPD.getDescription({
			Fluff = "Every note carries farther, rings truer, and lifts the hearts of those who march beside you.",
			Effects = [
				{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"All musical instrument skills build " + ::MSU.Text.colorPositive("20%") + " less [Fatigue|Concept.Fatigue]",
						"Increases the area of effect radius of musical instrument skills by " + ::MSU.Text.colorPositive("+1") + " tile",
						"Using a musical skill triggers a positive [Morale Check|Concept.MoraleCheck] on a randomly selected affected ally"
					]
				}
			]
		})
	},
	{
		Key = "SB_AggressiveSong",
		Name = "Aggressive Song",
		Description = ::UPD.getDescription({
			Fluff = "A war hymn to your brothers is a dirge to your foes.",
			Effects = [
				{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Using a musical instrument skill triggers a negative [Morale Check|Concept.MoraleCheck] on all enemies within its area of effect"
					]
				}
			]
		})
	},

	// -------------------------------------------------------------------------------------
	// Cultist Perk Group
	// -------------------------------------------------------------------------------------
	{
		Key = "SB_BloodSacrifice",
		Name = "Blood Sacrifice",
		Description = ::UPD.getDescription({
			Fluff = "Davkul demands blood — and rewards those who spill it freely.",
			Effects = [
				{
					Type = ::UPD.EffectType.Active,
					Description = [
						"Unlocks the [Share Blood|Skill+sb_share_blood_skill] skill while wielding a Dagger",
						"Take " + ::MSU.Text.colorNegative("20") + " [Hitpoint|Concept.Hitpoints] damage and gain " + ::MSU.Text.colorNegative("2") + " stacks of [$ $|Skill+bleeding_effect] to coat adjacent allies' weapons in blood and trigger all on-kill perks and abilities for them and yourself"
					]
				}
			]
		})
	},
	{
		Key = "SB_DerangedYell",
		Name = "Deranged Yell",
		Description = ::UPD.getDescription({
			Fluff = "A shriek torn from an unhinged throat can shatter even veteran nerves.",
			Effects = [
				{
					Type = ::UPD.EffectType.Active,
					Description = [
						"Unlocks the [Deranged Yell|Skill+sb_deranged_yell_skill] skill",
						"Trigger a negative [Morale Check|Concept.MoraleCheck] on all enemies in a short, wide cone hitting 2 adjacent tiles and 3 tiles behind them"
					]
				}
			]
		})
	},
	{
		Key = "SB_Heartseeker",
		Name = "Heartseeker",
		Description = ::UPD.getDescription({
			Fluff = "Once the first crimson drops fall, his eyes darken and every thrust finds the heart.",
			Effects = [
				{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Whenever you kill an enemy, gain " + ::MSU.Text.colorPositive("+15") + " [$ $|Concept.MeleeSkill] for " + ::MSU.Text.colorPositive("3") + " turns"
					]
				}
			]
		})
	},

	// -------------------------------------------------------------------------------------
	// Shield Perk Group Addition
	// -------------------------------------------------------------------------------------
	{
		Key = "SB_ShieldsUp",
		Name = "Shields Up!",
		Description = ::UPD.getDescription({
			Fluff = "Raise your shield and roar the command — the entire line locks together as one wall.",
			Requirement = "Shield",
			Effects = [
				{
					Type = ::UPD.EffectType.Active,
					Description = [
						"Unlocks the [Shields Up!|Skill+sb_shields_up_skill] skill while wielding a Shield",
						"Every allied brother with the [$ $|Skill+shieldwall] skill immediately activates [$ $|Skill+shieldwall_effect] and builds " + ::MSU.Text.colorNegative("15") + " [Fatigue|Concept.Fatigue]"
					]
				}
			]
		})
	}
];

foreach (newPerk in newPerks)
{
	::Const.Strings.PerkName[newPerk.Key] <- ::Reforged.Mod.Tooltips.parseString(newPerk.Name);
	::Const.Strings.PerkDescription[newPerk.Key] <- newPerk.Description;
}
