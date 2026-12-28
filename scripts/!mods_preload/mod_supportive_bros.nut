// =========================================================================================
// Supportive Bros - Mod Preload & Registration
// =========================================================================================
// Reworks and expands support items, banner postures, consumables, and support perk groups
// on top of Battle Brothers Reforged and Hardened.
// =========================================================================================

::SupportiveBros <- {
	ID = "mod_supportive_bros",
	Version = "1.0.0",
	Name = "Supportive Bros",

	BannerPosture = {
		Resolute = 0,
		Aggressive = 1,
		Defensive = 2
	},

	Temp = {
		MasterOfFireActive = false,
		MasterOfFireFaction = null
	}
};

::SupportiveBros.HooksMod <- ::Hooks.register(::SupportiveBros.ID, ::SupportiveBros.Version, ::SupportiveBros.Name);
::SupportiveBros.HooksMod.require([
	"mod_msu >= 1.2.6",
	"mod_dynamic_perks >= 0.5.0",
	"mod_reforged",
	"mod_hardened"
]);

local loadOrder = [
	">mod_msu",
	">mod_modular_vanilla",
	">mod_dynamic_perks",
	">mod_reforged",
	">mod_hardened",
	">mod_CER",
	">mod_backgrounds_and_events",
	">mod_balanced_backgrounds"
];

::SupportiveBros.HooksMod.queue(loadOrder, function()
{
	::SupportiveBros.Mod <- ::MSU.Class.Mod(::SupportiveBros.ID, ::SupportiveBros.Version, ::SupportiveBros.Name);
	::include("mod_supportive_bros/load");
});

::SupportiveBros.HooksMod.queue(loadOrder, function()
{
	::include("mod_supportive_bros/hooks_afterhooks/perk_groups");
}, ::Hooks.QueueBucket.AfterHooks);

::SupportiveBros.HooksMod.queue(loadOrder, function()
{
	::include("mod_supportive_bros/hooks_first_world_init/perks_adjusted");
}, ::Hooks.QueueBucket.FirstWorldInit);
