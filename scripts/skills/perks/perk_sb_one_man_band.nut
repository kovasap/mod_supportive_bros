// =========================================================================================
// Supportive Bros - One Man Band (T5 Musician Perk)
// =========================================================================================
// Grants +2 Bag Slots and allows playing musical instruments directly from the bag without
// equipping them. Visually swaps the instrument into the bro's hands briefly while playing.
// =========================================================================================

this.perk_sb_one_man_band <- ::inherit("scripts/skills/skill", {
	m = {
		AdditionalBagSlots = 2,
		BagSkills = [],
		IsSyncing = false
	},

	function create()
	{
		this.m.ID = "perk.sb_one_man_band";
		this.m.Name = ::Const.Strings.PerkName.SB_OneManBand;
		this.m.Description = ::Const.Strings.PerkDescription.SB_OneManBand;
		this.m.Icon = "ui/perks/perk_sb_one_man_band.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}

	function onUpdate( _properties )
	{
		if ("BagSlots" in _properties)
		{
			_properties.BagSlots += this.m.AdditionalBagSlots;
		}
	}

	function onAdded()
	{
		this.syncBagInstrumentSkills();
	}

	function onRemoved()
	{
		this.clearBagInstrumentSkills();
	}

	function onCombatStarted()
	{
		this.syncBagInstrumentSkills();
	}

	function onTurnStart()
	{
		this.syncBagInstrumentSkills();
	}

	function clearBagInstrumentSkills()
	{
		local container = this.getContainer();
		if (container == null)
		{
			this.m.BagSkills.clear();
			return;
		}

		foreach (s in this.m.BagSkills)
		{
			if (s != null && !s.isGarbage())
			{
				container.remove(s);
			}
		}
		this.m.BagSkills.clear();
	}

	function syncBagInstrumentSkills()
	{
		if (this.m.IsSyncing) return;
		local container = this.getContainer();
		if (container == null) return;
		local actor = container.getActor();
		if (actor == null || actor.isNull()) return;
		local items = actor.getItems();
		if (items == null) return;

		this.m.IsSyncing = true;

		// Prune stale entries from BagSkills
		for (local i = this.m.BagSkills.len() - 1; i >= 0; i--)
		{
			local s = this.m.BagSkills[i];
			if (s == null || s.isGarbage() || s.getContainer() != container)
			{
				this.m.BagSkills.remove(i);
			}
		}

		// Find musical skill IDs already provided by non-OMB sources (e.g. equipped Mainhand)
		local nonBagSkillIDs = {};
		foreach (s in container.m.Skills)
		{
			if (s == null || s.isGarbage()) continue;
			if ("SB_FromBagInstrument" in s.m && s.m.SB_FromBagInstrument) continue;
			if (::SupportiveBros.isMusicalSkill(s))
			{
				nonBagSkillIDs[s.getID()] <- true;
			}
		}

		// Scan bag slots for instruments and determine desired bag-granted skills
		local desired = {};
		local bagItems = items.getAllItemsAtSlot(::Const.ItemSlot.Bag);
		foreach (bagItem in bagItems)
		{
			if (bagItem == null) continue;
			local itemID = bagItem.getID();
			if (!(itemID in ::SupportiveBros.InstrumentBagSkills)) continue;

			foreach (entry in ::SupportiveBros.InstrumentBagSkills[itemID])
			{
				if (entry.ID in nonBagSkillIDs) continue;

				if (!(entry.ID in desired))
				{
					desired[entry.ID] <- {
						Script = entry.Script,
						Item = bagItem
					};
				}
				else if (entry.ID == "actives.sb_hasten")
				{
					// Prefer an unspent drum if carrying multiple drums in the bag
					local prevItem = desired[entry.ID].Item;
					local prevSpent = ("SB_HastenSpent" in prevItem.m) && prevItem.m.SB_HastenSpent;
					local currSpent = ("SB_HastenSpent" in bagItem.m) && bagItem.m.SB_HastenSpent;
					if (prevSpent && !currSpent)
					{
						desired[entry.ID].Item = bagItem;
					}
				}
			}
		}

		// Remove stale OMB skills that are no longer desired or point to a different item
		local keptByID = {};
		for (local i = this.m.BagSkills.len() - 1; i >= 0; i--)
		{
			local s = this.m.BagSkills[i];
			local sid = s.getID();
			local sItem = s.getItem();
			if (!(sid in desired) || sItem == null || sItem.isNull() || sItem != desired[sid].Item)
			{
				container.remove(s);
				this.m.BagSkills.remove(i);
			}
			else
			{
				keptByID[sid] <- s;
			}
		}

		// Add missing desired OMB skills
		foreach (sid, info in desired)
		{
			if (sid in keptByID) continue;

			local newSkill = ::new(info.Script);
			newSkill.setItem(info.Item);
			newSkill.m.SB_FromBagInstrument <- true;
			container.add(newSkill);
			this.m.BagSkills.push(newSkill);
		}

		this.m.IsSyncing = false;
	}
});
