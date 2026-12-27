// =========================================================================================
// Supportive Bros - Musician Special Perk Group
// =========================================================================================
// T1: Dancing Feet | T2: Quick Hands | T4: War Song | T5: One Man Band | T6: Musical Mastery | T7: Aggressive Song
// =========================================================================================

this.pg_special_sb_musician <- ::inherit(::DynamicPerks.Class.SpecialPerkGroup, {
	m = {
		BackgroundMultipliers = {
			// Guaranteed on core thematic backgrounds (Vanilla)
			["background.minstrel"]               = -1,
			["background.juggler"]                = -1,
			["background.belly_dancer"]           = -1,

			// High chance on secondary thematic backgrounds (Vanilla + XBE)
			["background.gambler"]                = 8.0,
			["background.pimp"]                   = 8.0,
			["background.adventurous_noble"]      = 8.0,
			["background.eunuch"]                 = 8.0,
			["background.barbarian"]              = 8.0,
			["background.hackflows_barkeep"]      = 8.0,
			["background.hackflows_con_artist"]   = 8.0,
			["background.hackflows_painter"]      = 8.0,
			["background.hackflows_folk_hero"]    = 8.0,
			["background.hackflows_pirate"]       = 8.0,

			// Moderate chance on fitting backgrounds
			["background.apprentice"]             = 4.0,
			["background.messenger"]              = 4.0,
			["background.peddler"]                = 4.0,
			["background.servant"]                = 4.0,
			["background.squire"]                 = 4.0,
			["background.vagabond"]               = 4.0,
			["background.wildman"]                = 4.0,
			["background.hackflows_drifter"]      = 4.0,
			["background.hackflows_roofer"]       = 4.0,
			["background.hackflows_dissenter"]    = 4.0,
			["background.hackflows_outlander"]    = 4.0,
			["background.hackflows_cobbler"]      = 4.0,

			// Forbidden on grim/fanatical backgrounds
			["background.cultist"]                = 0,
			["background.converted_cultist"]      = 0,
			["background.flagellant"]             = 0,
			["background.monk_turned_flagellant"] = 0,
			["background.hackflows_hangman"]      = 0,
			["background.hackflows_torturer"]     = 0
		}
	},

	function create()
	{
		this.special_perk_group.create();
		this.m.ID = "pg.special.sb_musician";
		this.m.Name = "Musician";
		this.m.Icon = "ui/perk_groups/sb_musician.png";
		this.m.Chance = 3;
		this.m.Tree = [
			["perk.sb_dancing_feet"],
			["perk.quick_hands"],
			[],
			["perk.sb_war_song"],
			["perk.sb_one_man_band"],
			["perk.sb_musical_mastery"],
			["perk.sb_aggressive_song"]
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
