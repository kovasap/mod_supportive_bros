// =========================================================================================
// Supportive Bros - Bandages Crafting Blueprint (4 Pieces of Cloth Armor)
// =========================================================================================
// Accepts any 4 light cloth body armors (shirts, tunics, sackcloth, robes, aprons, etc.)
// from the stash, automatically consuming the 4 cheapest matching pieces first.
// =========================================================================================

this.sb_bandage_blueprint <- ::inherit("scripts/crafting/blueprint", {
	m = {
		RequiredCount = 4,
		ClothArmorIDs = {
			["armor.body.tattered_sackcloth"]  = true,
			["armor.body.sackcloth"]           = true,
			["armor.body.cloth_sash"]          = true,
			["armor.body.linen_tunic"]         = true,
			["armor.body.monk_robe"]           = true,
			["armor.body.apron"]               = true,
			["armor.body.butcher_apron"]       = true,
			["armor.body.undertaker_apron"]    = true,
			["armor.body.wizard_robe"]         = true,
			["armor.body.noble_tunic"]         = true,
			["armor.body.nomad_robe"]          = true,
			["armor.body.thick_tunic"]         = true,
			["armor.body.thick_dark_tunic"]    = true,
			["armor.body.thick_nomad_robe"]    = true,
			["armor.body.padded_surcoat"]      = true,
			["armor.body.rugged_surcoat"]      = true,
			["armor.body.rugged_dark_surcoat"] = true,
			["armor.body.gambeson"]            = true,
			["armor.body.blotched_gambeson"]   = true,
			["armor.body.ancient_ripped_cloth"] = true
		}
	},

	function create()
	{
		this.blueprint.create();
		this.m.ID = "blueprint.sb_bandage";
		this.m.PreviewCraftable = ::new("scripts/items/accessory/bandage_item");
		this.m.Cost = 50;
		local ingredients = [
			{
				Script = "scripts/items/armor/linen_tunic",
				Num = this.m.RequiredCount
			}
		];
		this.init(ingredients);
	}

	function isClothArmor( _item )
	{
		if (_item == null) return false;
		return _item.getID() in this.m.ClothArmorIDs;
	}

	function getMatchingClothArmors()
	{
		local matches = [];
		foreach (item in ::World.Assets.getStash().getItems())
		{
			if (this.isClothArmor(item))
			{
				matches.push(item);
			}
		}
		// Sort cheapest first so crafting consumes tattered sackcloth/tunics before pricey robes
		matches.sort(function( _a, _b ) {
			local va = _a.getValue();
			local vb = _b.getValue();
			if (va < vb) return -1;
			if (va > vb) return 1;
			return 0;
		});
		return matches;
	}

	function getTooltipForComponent( _idx )
	{
		return [
			{
				id = 1,
				type = "title",
				text = "Cloth Armor"
			},
			{
				id = 2,
				type = "description",
				text = "Any piece of cloth body armor (such as Linen Tunics, Sackcloth, Tattered Sackcloth, Cloth Sashes, Robes, Aprons, Thick Tunics, Surcoats, or Gambesons). The cheapest matching pieces in your stash are used first."
			}
		];
	}

	function isCraftable()
	{
		return this.getMatchingClothArmors().len() >= this.m.RequiredCount;
	}

	function isPartlyCraftable()
	{
		return this.getMatchingClothArmors().len() > 0;
	}

	function getIngredients()
	{
		local ret = [];
		local num = this.getMatchingClothArmors().len();
		local c = this.m.PreviewComponents[0];

		for (local j = 1; j <= this.m.RequiredCount; j++)
		{
			ret.push({
				InstanceID = 0,
				ImagePath = c.Instance.getIcon(),
				IsMissing = j > num
			});
		}

		return ret;
	}

	function craft()
	{
		if (!this.isQualified() || !this.isCraftable())
		{
			return;
		}

		this.updateAchievement("IMadeThis", 1, 1);
		local stash = ::World.Assets.getStash();
		local hasAlchemist = ::World.Retinue.hasFollower("follower.alchemist");
		local matches = this.getMatchingClothArmors();

		for (local j = 0; j < this.m.RequiredCount && j < matches.len(); j++)
		{
			local item = matches[j];
			if (!hasAlchemist || item.getMagicNumber() > 25)
			{
				stash.remove(item);
			}
			else
			{
				item.setMagicNumber(::Math.rand(1, 100));
			}
		}

		++this.m.TimesCrafted;
		this.onCraft(stash);
	}

	function onCraft( _stash )
	{
		_stash.add(::new("scripts/items/accessory/bandage_item"));
	}
});
