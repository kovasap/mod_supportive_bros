// =========================================================================================
// Supportive Bros - Asset Manager Hook (Post-Battle Consumable Refills)
// =========================================================================================
// Refills spent (0/1) tactical consumables after battle — and whenever supplies are
// replenished — using Medical Supplies, Tools, and/or Ammunition, mirroring quiver refills.
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/states/world/asset_manager", function(q) {
	q.m.SB_IsRefillingConsumables <- false;

	q.SB_refillConsumables <- function()
	{
		if (this.m.SB_IsRefillingConsumables) return;
		if (::MSU.Serialization.isLoading()) return;
		if (!("World" in ::getroottable()) || ::World == null || ::World.getPlayerRoster() == null) return;

		this.m.SB_IsRefillingConsumables = true;

		local refilledAny = false;

		local tryRefill = function( _item, _isOnBro )
		{
			if (_item == null) return;
			if (!("SB_Refillable" in _item.m) || !_item.m.SB_Refillable) return;
			if (_item.m.Condition >= 1.0) return;

			local medCost = _item.m.SB_RefillMedicine;
			local toolCost = _item.m.SB_RefillTools;
			local ammoCost = _item.m.SB_RefillAmmo;

			if (this.m.Medicine < medCost || this.m.ArmorParts < toolCost || this.m.Ammo < ammoCost)
			{
				return;
			}

			this.m.Medicine -= medCost;
			this.m.ArmorParts -= toolCost;
			this.m.Ammo -= ammoCost;
			_item.m.Condition = 1.0;

			if (_isOnBro && _item.isEquipped())
			{
				_item.updateAppearance();
			}

			refilledAny = true;
		}.bindenv(this);

		// Priority 1: Equipped and bagged items on player roster brothers
		foreach (bro in ::World.getPlayerRoster().getAll())
		{
			foreach (item in bro.getItems().getAllItems())
			{
				tryRefill(item, true);
			}
		}

		// Priority 2: Items stored in the company stash
		if (this.m.Stash != null)
		{
			foreach (item in this.m.Stash.getItems())
			{
				tryRefill(item, false);
			}
		}

		if (refilledAny && ::World.State != null && ::World.State.getCurrentTown() != null)
		{
			::World.State.getTownScreen().updateAssets();
		}

		this.m.SB_IsRefillingConsumables = false;
	}

	q.refillAmmo = @(__original) function()
	{
		__original();
		this.SB_refillConsumables();
	}

	q.setMedicine = @(__original) function( _f )
	{
		__original(_f);
		this.SB_refillConsumables();
	}

	q.addMedicine = @(__original) function( _f )
	{
		__original(_f);
		if (_f > 0) this.SB_refillConsumables();
	}

	q.setArmorParts = @(__original) function( _f )
	{
		__original(_f);
		this.SB_refillConsumables();
	}

	q.addArmorParts = @(__original) function( _f )
	{
		__original(_f);
		if (_f > 0) this.SB_refillConsumables();
	}

	q.addAmmo = @(__original) function( _f )
	{
		__original(_f);
		if (_f > 0) this.SB_refillConsumables();
	}
});
