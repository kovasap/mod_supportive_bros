// =========================================================================================
// Supportive Bros - Fallback Goblin Poison Blueprint (Active Only When mod_CER Is Not Loaded)
// =========================================================================================

this.sb_goblin_poison_blueprint <- ::inherit("scripts/crafting/blueprint", {
	m = {},
	function isValid()
	{
		return !::Hooks.hasMod("mod_CER");
	}

	function create()
	{
		this.blueprint.create();
		this.m.ID = "blueprint.sb_goblin_poison";
		this.m.PreviewCraftable = ::new("scripts/items/accessory/poison_item");
		this.m.Cost = 200;
		local ingredients = [
			{
				Script = "scripts/items/misc/poison_gland_item",
				Num = 4
			},
			{
				Script = "scripts/items/misc/acidic_saliva_item",
				Num = 4
			}
		];
		this.init(ingredients);
	}

	function onCraft( _stash )
	{
		_stash.add(::new("scripts/items/accessory/poison_item"));
	}
});
