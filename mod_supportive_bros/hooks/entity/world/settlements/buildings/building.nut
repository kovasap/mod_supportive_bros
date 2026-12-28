// =========================================================================================
// Supportive Bros - Building Hook (Remove Refillable Tactical Consumables from Stores)
// =========================================================================================
// Filters all 12 refillable tactical consumables out of every settlement shop inventory
// (Marketplaces, Alchemists, Fletchers, Temples, etc.) so crafting is the only way to
// acquire them. Pre-battle stash potions & mushrooms remain unaffected.
// =========================================================================================

local blockedShopScripts = {
	["accessory/bandage_item"]         = true,
	["accessory/antidote_item"]        = true,
	["accessory/poison_item"]          = true,
	["accessory/spider_poison_item"]   = true,
	["tools/throwing_net"]             = true,
	["tools/reinforced_throwing_net"]  = true,
	["tools/smoke_bomb_item"]          = true,
	["tools/daze_bomb_item"]           = true,
	["tools/fire_bomb_item"]           = true,
	["tools/acid_flask_item"]          = true,
	["tools/holy_water_item"]          = true,
	["tools/rf_grave_chill_bomb_item"] = true
};

::SupportiveBros.HooksMod.hook("scripts/entity/world/settlements/buildings/building", function(q) {
	q.fillStash = @(__original) function( _list, _stash, _priceMult, _allowDamagedEquipment = false )
	{
		if (_list != null && _list.len() > 0)
		{
			local filtered = [];
			foreach (entry in _list)
			{
				if (entry != null && ("S" in entry) && (entry.S in blockedShopScripts))
				{
					continue;
				}
				filtered.push(entry);
			}
			return __original(filtered, _stash, _priceMult, _allowDamagedEquipment);
		}
		return __original(_list, _stash, _priceMult, _allowDamagedEquipment);
	}
});
