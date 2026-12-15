// =========================================================================================
// Supportive Bros - Town Marketplaces Hook
// =========================================================================================
// Ensures all musical instruments (Lute, Flute, Drums, War Horn) are findable in both
// northern and southern town marketplaces.
// =========================================================================================

local function addSupportItemsToMarket( _list, _settlement )
{
	local hasLute = false;
	local hasDrum = false;

	foreach (entry in _list)
	{
		if (entry.S == "weapons/lute") hasLute = true;
		if (entry.S == "weapons/barbarians/drum_item") hasDrum = true;
	}

	// Ensure Lute is findable across markets (not only small non-military towns)
	if (!hasLute)
	{
		_list.push({
			R = 80,
			P = 1.0,
			S = "weapons/lute"
		});
	}

	// Flute - available in all town markets
	_list.push({
		R = 75,
		P = 1.0,
		S = "weapons/sb_flute"
	});

	// War Horn - available in all town markets (slightly more common in larger/military towns)
	_list.push({
		R = (_settlement.getSize() >= 2 || _settlement.isMilitary()) ? 70 : 82,
		P = 1.0,
		S = "weapons/sb_horn"
	});

	// Barbarian Drums - ensure findable in town markets
	if (!hasDrum)
	{
		_list.push({
			R = 85,
			P = 1.0,
			S = "weapons/barbarians/drum_item"
		});
	}
}

::SupportiveBros.HooksMod.hook("scripts/entity/world/settlements/buildings/marketplace_building", function(q) {
	q.getDefaultShopList = @(__original) function()
	{
		local ret = __original();
		addSupportItemsToMarket(ret, this.getSettlement());
		return ret;
	}
});

::SupportiveBros.HooksMod.hook("scripts/entity/world/settlements/buildings/marketplace_oriental_building", function(q) {
	q.getDefaultShopList = @(__original) function()
	{
		local ret = __original();
		addSupportItemsToMarket(ret, this.getSettlement());
		return ret;
	}
});
