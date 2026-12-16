// =========================================================================================
// Supportive Bros - Cultist Special Perk Group
// =========================================================================================
// T3: Blood Sacrifice, Menacing | T5: Deranged Yell, Fearsome | T7: Heartseeker
// =========================================================================================

this.pg_special_sb_cultist <- ::inherit(::DynamicPerks.Class.SpecialPerkGroup, {
	m = {
		BackgroundMultipliers = {
			// Guaranteed on core thematic backgrounds (Vanilla + XBE)
			["background.cultist"]                = -1,
			["background.converted_cultist"]      = -1,
			["background.flagellant"]             = -1,
			["background.monk_turned_flagellant"] = -1,
			["background.hackflows_torturer"]     = -1,
			["background.hackflows_hangman"]      = -1,

			// High chance on secondary thematic backgrounds
			["background.butcher"]                = 10.0,
			["background.executioner"]            = 10.0,
			["background.killer_on_the_run"]      = 10.0,
			["background.gravedigger"]            = 10.0,
			["background.graverobber"]            = 10.0,
			["background.pacified_flagellant"]    = 10.0,
			["background.crucified"]              = 10.0,
			["background.hackflows_leper"]        = 10.0,
			["background.hackflows_berserker"]    = 10.0,
			["background.hackflows_druid"]        = 10.0,

			// Moderate chance on fitting backgrounds
			["background.anatomist"]              = 4.0,
			["background.beggar"]                 = 4.0,
			["background.cripple"]                = 4.0,
			["background.wildman"]                = 4.0,
			["background.barbarian"]              = 4.0,
			["background.assassin"]               = 4.0,
			["background.assassin_southern"]      = 4.0,
			["background.ratcatcher"]             = 4.0,
			["background.hackflows_dissenter"]    = 4.0,
			["background.hackflows_outlander"]    = 4.0,
			["background.hackflows_surgeon"]      = 4.0,

			// Forbidden on pious/noble/witchhunter backgrounds
			["background.monk"]                       = 0,
			["background.paladin"]                    = 0,
			["background.old_paladin"]                = 0,
			["background.crusader"]                   = 0,
			["background.witchhunter"]                = 0,
			["background.adventurous_noble"]          = 0,
			["background.regent_in_absentia"]         = 0,
			["background.hackflows_paladin_commander"] = 0
		}
	},

	function create()
	{
		this.special_perk_group.create();
		this.m.ID = "pg.special.sb_cultist";
		this.m.Name = "Cultist";
		this.m.Icon = "ui/perk_groups/sb_cultist.png";
		this.m.Chance = 2;
		this.m.Tree = [
			[],
			[],
			["perk.sb_blood_sacrifice", "perk.rf_menacing"],
			[],
			["perk.sb_deranged_yell", "perk.fearsome"],
			[],
			["perk.sb_heartseeker"]
		];
	}

	function getSelfMultiplier( _perkTree )
	{
		local actor = _perkTree.getActor();
		local bg = actor != null ? actor.getBackground() : null;
		if (bg != null)
		{
			local id = bg.getID();
			if (id in this.m.BackgroundMultipliers)
			{
				return this.m.BackgroundMultipliers[id];
			}
		}
		return 1.0;
	}
});
