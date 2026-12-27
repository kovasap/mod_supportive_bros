// =========================================================================================
// Supportive Bros - Item Container Hook (One Man Band Bag Instrument Sync)
// =========================================================================================
// Keeps One Man Band's bag-granted musical skills in sync whenever items are equipped,
// unequipped, or moved in/out of bag slots, and cancels stale visual instrument swaps on
// manual weapon switches.
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/items/item_container", function(q) {
	local syncOMB = function( _container, _bumpVisualSwap = false )
	{
		if (::MSU.Serialization.isLoading()) return;
		if (_container.m.Actor == null || _container.m.Actor.isNull()) return;

		if (_bumpVisualSwap)
		{
			local actor = _container.m.Actor;
			if ("SB_VisualSwapToken" in actor.m)
			{
				actor.m.SB_VisualSwapToken++;
			}
		}

		local skills = _container.m.Actor.getSkills();
		if (skills == null) return;
		local omb = skills.getSkillByID("perk.sb_one_man_band");
		if (omb != null)
		{
			omb.syncBagInstrumentSkills();
		}
	};

	q.addToBag = @(__original) function( _item, _slot = -1 )
	{
		local ret = __original(_item, _slot);
		if (ret) syncOMB(this, false);
		return ret;
	}

	q.removeFromBag = @(__original) function( _item )
	{
		local ret = __original(_item);
		if (ret) syncOMB(this, false);
		return ret;
	}

	q.removeFromBagSlot = @(__original) function( _slot )
	{
		local ret = __original(_slot);
		if (ret) syncOMB(this, false);
		return ret;
	}

	q.equip = @(__original) function( _item )
	{
		local ret = __original(_item);
		if (ret) syncOMB(this, true);
		return ret;
	}

	q.unequip = @(__original) function( _item )
	{
		local ret = __original(_item);
		if (ret) syncOMB(this, true);
		return ret;
	}
});
