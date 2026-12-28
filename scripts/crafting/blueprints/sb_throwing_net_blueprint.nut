// =========================================================================================
// Supportive Bros - Fallback Throwing Net Blueprint (Active Only When mod_CER Is Not Loaded)
// =========================================================================================

this.sb_throwing_net_blueprint <- ::inherit("scripts/crafting/blueprint", {
	m = {},
	function isValid()
	{
		return !::Hooks.hasMod("mod_CER");
	}

	function create()
	{
		this.blueprint.create();
		this.m.ID = "blueprint.sb_throwing_net";
		this.m.PreviewCraftable = ::new("scripts/items/tools/throwing_net");
		this.m.Cost = 200;
		local ingredients = [
			{
				Script = "scripts/items/misc/serpent_skin_item",
				Num = 4
			}
		];
		this.init(ingredients);
	}

	function onCraft( _stash )
	{
		_stash.add(::new("scripts/items/tools/throwing_net"));
	}
});
