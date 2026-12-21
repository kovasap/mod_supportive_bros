// =========================================================================================
// Supportive Bros - AfterHooks Perk Group Changes
// =========================================================================================
// Runs after Reforged and Hardened have instantiated all Dynamic Perks perk groups:
//   1. Removes the Tactician perk group ("pg.rf_tactician") entirely.
//   2. Registers our 3 new Special Perk Groups (Alchemist, Musician, Cultist).
//   3. Recomputes PerkGroupIDs back-references in ::Const.Perks.LookupMap.
// =========================================================================================

// 1. Remove Tactician perk group completely
if (::DynamicPerks.PerkGroups.findById("pg.rf_tactician") != null)
{
	::DynamicPerks.PerkGroups.remove("pg.rf_tactician");
}

local sharedPgc = ::DynamicPerks.PerkGroupCategories.findById("pgc.rf_shared_1");
if (sharedPgc != null)
{
	sharedPgc.removePerkGroup("pg.rf_tactician");
}

// 2. Register Alchemist, Musician, and Cultist Special Perk Groups
::DynamicPerks.PerkGroups.add(::new("scripts/mods/mod_supportive_bros/perk_groups/special/pg_special_sb_alchemist"));
::DynamicPerks.PerkGroups.add(::new("scripts/mods/mod_supportive_bros/perk_groups/special/pg_special_sb_musician"));
::DynamicPerks.PerkGroups.add(::new("scripts/mods/mod_supportive_bros/perk_groups/special/pg_special_sb_cultist"));

// 3. Add Shields Up! to Tier 6 of the Shield perk group
local pgShieldGroup = ::DynamicPerks.PerkGroups.findById("pg.rf_shield");
if (pgShieldGroup != null)
{
	pgShieldGroup.addPerk("perk.sb_shields_up", 6);
}

// 3. Recompute PerkGroupIDs on ::Const.Perks.LookupMap (matching Hardened's post-edit refresh)
foreach (perk in ::Const.Perks.LookupMap)
{
	perk.PerkGroupIDs = [];
}

foreach (perkGroup in ::DynamicPerks.PerkGroups.getAll())
{
	local tree = perkGroup.getTree();
	for (local tier = 0; tier < tree.len(); tier++)
	{
		foreach (perkID in tree[tier])
		{
			local perk = ::Const.Perks.findById(perkID);
			if (perk != null)
			{
				perk.PerkGroupIDs.push(perkGroup.getID());
			}
		}
	}
}
