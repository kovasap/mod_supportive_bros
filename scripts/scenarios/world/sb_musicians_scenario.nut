// =========================================================================================
// Supportive Bros - Musicians Testing Origin
// =========================================================================================
// Starts with 6 level-ready brothers (each with 11 pending level-ups & 11 perk points)
// covering all three new Special Perk Groups (Musician, Alchemist, Cultist) plus frontline
// Banner & Shieldbearers, and every new/modified item in equipment & stash.
// =========================================================================================

this.sb_musicians_scenario <- ::inherit("scripts/scenarios/world/starting_scenario", {
	m = {},
	function create()
	{
		this.m.ID = "scenario.sb_musicians";
		this.m.Name = "Supportive Bros - Musicians";
		this.m.Description = "[p=c][img]gfx/ui/events/event_80.png[/img][/p][p]A traveling troupe of musicians, alchemists, cultists, and veteran guards — fully stocked with instruments, banner, poisons, pots, and bandages to put every Supportive Bros mechanic through its paces.\n\n[color=#bcad8c]Full Troupe:[/color] Start with 6 brothers spanning the Musician, Alchemist, and Cultist perk groups plus a Bannerman and Shieldbearer.\n[color=#bcad8c]Veteran Sandbox:[/color] Every starting brother begins with 11 pending level-ups and 11 perk points.\n[color=#bcad8c]Full Arsenal:[/color] Begin with the Flute, War Horn, Lute, Drums, Company Banner, multi-use Poisons, all multi-use Pots & Flasks, Bandages, Daggers, and Shields.[/p]";
		this.m.Difficulty = 1;
		this.m.Order = 2;
		this.m.IsFixedLook = true;
		this.m.RF_RebuildPerkTreeAfterSpawn = false;
	}

	function isValid()
	{
		return true;
	}

	function onSpawnAssets()
	{
		local roster = ::World.getPlayerRoster();

		local specs = [
			{ bg = "minstrel_background",        pg = "pg.special.sb_musician",  pos = 12 },
			{ bg = "juggler_background",         pg = "pg.special.sb_musician",  pos = 13 },
			{ bg = "anatomist_background",       pg = "pg.special.sb_alchemist", pos = 14 },
			{ bg = "cultist_background",         pg = "pg.special.sb_cultist",   pos = 4  },
			{ bg = "retired_soldier_background", pg = null,                      pos = 5  },
			{ bg = "caravan_hand_background",    pg = "pg.rf_shield",            pos = 3  }
		];

		local bros = [];
		foreach (spec in specs)
		{
			local bro = roster.create("scripts/entity/tactical/player");
			bro.m.HireTime = ::Time.getVirtualTimeF();
			bro.setStartValuesEx([ spec.bg ]);
			bro.setPlaceInFormation(spec.pos);

			// Ensure the intended new Special Perk Group is present
			if (spec.pg != null && !bro.getPerkTree().hasPerkGroup(spec.pg))
			{
				bro.getPerkTree().addPerkGroup(spec.pg);
			}

			// Grant 11 pending level-ups and 11 perk points
			bro.m.Level = 12;
			bro.m.LevelUps = 11;
			bro.m.PerkPoints = 11;
			bro.m.XP = ::Const.LevelXP[11];

			// Strip random starter weapons/offhands/bag items so we can equip clean test loadouts
			local items = bro.getItems();
			local mh = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
			if (mh != null) items.unequip(mh);
			local oh = items.getItemAtSlot(::Const.ItemSlot.Offhand);
			if (oh != null) items.unequip(oh);
			foreach (bagItem in items.getAllItemsAtSlot(::Const.ItemSlot.Bag))
			{
				items.removeFromBag(bagItem);
			}

			bros.push(bro);
		}

		// 1. Minstrel (Musician) - Flute equipped, Lute in bag
		{
			local items = bros[0].getItems();
			items.equip(::new("scripts/items/weapons/sb_flute"));
			items.addToBag(::new("scripts/items/weapons/lute"));
		}

		// 2. Juggler (Musician) - War Horn (1H) + Heater Shield equipped, Barbarian Drums in bag
		{
			local items = bros[1].getItems();
			items.equip(::new("scripts/items/weapons/sb_horn"));
			local shield = ::new("scripts/items/shields/heater_shield");
			shield.onPaintInCompanyColors();
			items.equip(shield);
			items.addToBag(::new("scripts/items/weapons/barbarians/drum_item"));
		}

		// 3. Anatomist (Alchemist) - Dagger + Fire Pot (1/1) equipped; Bandages & Goblin Poison (1/1) in bag
		{
			local items = bros[2].getItems();
			items.equip(::new("scripts/items/weapons/dagger"));
			items.equip(::new("scripts/items/tools/fire_bomb_item"));
			items.addToBag(::new("scripts/items/accessory/bandage_item"));
			items.addToBag(::new("scripts/items/accessory/poison_item"));
		}

		// 4. Cultist (Cultist) - Rondel Dagger (for Share Blood) + Heater Shield
		{
			local items = bros[3].getItems();
			items.equip(::new("scripts/items/weapons/rondel_dagger"));
			local shield = ::new("scripts/items/shields/heater_shield");
			shield.onPaintInCompanyColors();
			items.equip(shield);
		}

		// 5. Retired Soldier (Bannerman) - Company Banner equipped, Arming Sword + Heater Shield in bag
		{
			local items = bros[4].getItems();
			local banner = ::new("scripts/items/tools/player_banner");
			banner.setVariant(::World.Assets.getBannerID());
			items.equip(banner);
			items.addToBag(::new("scripts/items/weapons/arming_sword"));
			local shield = ::new("scripts/items/shields/heater_shield");
			shield.onPaintInCompanyColors();
			items.addToBag(shield);
		}

		// 6. Caravan Hand (Frontline Shieldbearer for testing Shields Up! & Banner Postures)
		{
			local items = bros[5].getItems();
			items.equip(::new("scripts/items/weapons/boar_spear"));
			local shield = ::new("scripts/items/shields/heater_shield");
			shield.onPaintInCompanyColors();
			items.equip(shield);
		}

		// Stock company stash with all modified items for easy swapping/testing
		local stash = ::World.Assets.getStash();
		stash.add(::new("scripts/items/supplies/cured_venison_item"));
		stash.add(::new("scripts/items/supplies/cured_venison_item"));

		// Musical instruments
		stash.add(::new("scripts/items/weapons/sb_flute"));
		stash.add(::new("scripts/items/weapons/sb_horn"));
		stash.add(::new("scripts/items/weapons/lute"));
		stash.add(::new("scripts/items/weapons/barbarians/drum_item"));

		// Refillable poisons, bandages, treated bandages, antidote, and net (1/1)
		stash.add(::new("scripts/items/accessory/poison_item"));
		stash.add(::new("scripts/items/accessory/spider_poison_item"));
		stash.add(::new("scripts/items/accessory/bandage_item"));
		stash.add(::new("scripts/items/accessory/sb_treated_bandage_item"));
		stash.add(::new("scripts/items/accessory/antidote_item"));
		stash.add(::new("scripts/items/tools/throwing_net"));

		// All 6 refillable pots & flasks (1/1)
		stash.add(::new("scripts/items/tools/fire_bomb_item"));
		stash.add(::new("scripts/items/tools/daze_bomb_item"));
		stash.add(::new("scripts/items/tools/smoke_bomb_item"));
		stash.add(::new("scripts/items/tools/acid_flask_item"));
		stash.add(::new("scripts/items/tools/holy_water_item"));
		stash.add(::new("scripts/items/tools/rf_grave_chill_bomb_item"));

		// Extra dagger & shields for testing
		stash.add(::new("scripts/items/weapons/rondel_dagger"));
		stash.add(::new("scripts/items/shields/heater_shield"));

		::World.Assets.m.Money = ::World.Assets.m.Money + 3000;
		::World.Assets.m.ArmorParts = ::Math.max(::World.Assets.m.ArmorParts, 40);
		::World.Assets.m.Medicine = ::Math.max(::World.Assets.m.Medicine, 30);
		::World.Assets.m.Ammo = ::Math.max(::World.Assets.m.Ammo, 60);
	}

	function onSpawnPlayer()
	{
		local randomVillage;

		for (local i = 0; i != ::World.EntityManager.getSettlements().len(); i++)
		{
			randomVillage = ::World.EntityManager.getSettlements()[i];

			if (!randomVillage.isMilitary() && !randomVillage.isIsolatedFromRoads() && randomVillage.getSize() >= 2 && !randomVillage.isSouthern())
			{
				break;
			}
		}

		local randomVillageTile = randomVillage.getTile();
		local navSettings = ::World.getNavigator().createSettings();
		navSettings.ActionPointCosts = ::Const.World.TerrainTypeNavCost_Flat;

		do
		{
			local x = ::Math.rand(::Math.max(2, randomVillageTile.SquareCoords.X - 4), ::Math.min(::Const.World.Settings.SizeX - 2, randomVillageTile.SquareCoords.X + 4));
			local y = ::Math.rand(::Math.max(2, randomVillageTile.SquareCoords.Y - 4), ::Math.min(::Const.World.Settings.SizeY - 2, randomVillageTile.SquareCoords.Y + 4));

			if (!::World.isValidTileSquare(x, y))
			{
				continue;
			}

			local tile = ::World.getTileSquare(x, y);
			if (tile.Type == ::Const.World.TerrainType.Ocean || tile.Type == ::Const.World.TerrainType.Shore || tile.IsOccupied)
			{
				continue;
			}

			if (tile.getDistanceTo(randomVillageTile) <= 1)
			{
				continue;
			}

			local path = ::World.getNavigator().findPath(tile, randomVillageTile, navSettings, 0);
			if (!path.isEmpty())
			{
				randomVillageTile = tile;
				break;
			}
		}
		while (1);

		::World.State.m.Player = ::World.spawnEntity("scripts/entity/world/player_party", randomVillageTile.Coords.X, randomVillageTile.Coords.Y);
		::World.Assets.updateLook(14);
		::World.getCamera().setPos(::World.State.m.Player.getPos());
	}
});
