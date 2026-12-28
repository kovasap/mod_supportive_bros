// =========================================================================================
// Supportive Bros - Fallback Holy Water Blueprint (Active Only When mod_CER Is Not Loaded)
// =========================================================================================

this.sb_holy_water_blueprint <- ::inherit("scripts/crafting/blueprint", {
	m = {},
	function isValid()
	{
		return !::Hooks.hasMod("mod_CER");
	}

	function create()
	{
		this.blueprint.create();
		this.m.ID = "blueprint.sb_holy_water";
		this.m.PreviewCraftable = ::new("scripts/items/tools/holy_water_item");
		this.m.Cost = 700;
		local ingredients = [
			{
				Script = "scripts/items/misc/serpent_skin_item",
				Num = 4
			},
			{
				Script = "scripts/items/loot/rf_geist_tear_item",
				Num = 8
			}
		];
		this.init(ingredients);
	}

	function onCraft( _stash )
	{
		_stash.add(::new("scripts/items/tools/holy_water_item"));
	}
});
