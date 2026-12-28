// =========================================================================================
// Supportive Bros - Medicinally Treated Bandages Crafting Blueprint
// =========================================================================================
// Crafted from 4 Spider Silk and 4 Poison Glands (4x material cost for permanent refillable
// consumables).
// =========================================================================================

this.sb_treated_bandage_blueprint <- ::inherit("scripts/crafting/blueprint", {
	m = {},
	function create()
	{
		this.blueprint.create();
		this.m.ID = "blueprint.sb_treated_bandage";
		this.m.PreviewCraftable = ::new("scripts/items/accessory/sb_treated_bandage_item");
		this.m.Cost = 250;
		local ingredients = [
			{
				Script = "scripts/items/misc/spider_silk_item",
				Num = 4
			},
			{
				Script = "scripts/items/misc/poison_gland_item",
				Num = 4
			}
		];
		this.init(ingredients);
	}

	function onCraft( _stash )
	{
		_stash.add(::new("scripts/items/accessory/sb_treated_bandage_item"));
	}
});
