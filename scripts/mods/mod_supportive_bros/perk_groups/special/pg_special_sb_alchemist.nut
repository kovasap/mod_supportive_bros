// =========================================================================================
// Supportive Bros - Alchemist Special Perk Group
// =========================================================================================
// T1: Battle Medic | T2: Perfumer | T4: Poisoner | T6: Rejuvenating Formula | T7: Master of Fire
// =========================================================================================

this.pg_special_sb_alchemist <- ::inherit(::DynamicPerks.Class.SpecialPerkGroup, {
	m = {
		BackgroundMultipliers = {
			// Guaranteed on core thematic backgrounds (Vanilla + XBE)
			["background.anatomist"]             = -1,
			["background.witchhunter"]           = -1,
			["background.beast_slayer"]          = -1,
			["background.hackflows_herbalist"]   = -1,
			["background.hackflows_surgeon"]     = -1,
			["background.hackflows_druid"]       = -1,

			// High chance on secondary thematic backgrounds
			["background.assassin"]              = 8.0,
			["background.assassin_southern"]     = 8.0,
			["background.historian"]             = 8.0,
			["background.monk"]                  = 8.0,
			["background.ratcatcher"]            = 8.0,
			["background.hackflows_cook"]        = 8.0,
			["background.hackflows_gardener"]    = 8.0,
			["background.hackflows_painter"]     = 8.0,
			["background.hackflows_torturer"]    = 8.0,

			// Moderate chance on fitting backgrounds
			["background.hunter"]                = 4.0,
			["background.poacher"]               = 4.0,
			["background.houndmaster"]           = 4.0,
			["background.apprentice"]            = 4.0,
			["background.killer_on_the_run"]     = 4.0,
			["background.hackflows_bounty_hunter"] = 4.0,
			["background.hackflows_cartographer"]  = 4.0,
			["background.hackflows_leper"]         = 4.0,
			["background.hackflows_locksmith"]     = 4.0,
			["background.hackflows_atilliator"]    = 4.0,

			// Forbidden on backgrounds unsuited to alchemy
			["background.wildman"]               = 0,
			["background.barbarian"]             = 0
		}
	},

	function create()
	{
		this.special_perk_group.create();
		this.m.ID = "pg.special.sb_alchemist";
		this.m.Name = "Alchemist";
		this.m.Icon = "ui/perk_groups/sb_alchemist.png";
		this.m.Chance = 3;
		this.m.Tree = [
			["perk.sb_healer"],
			["perk.sb_perfumer"],
			[],
			["perk.sb_poisoner"],
			[],
			["perk.sb_back_from_the_brink"],
			["perk.sb_master_of_fire"]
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
