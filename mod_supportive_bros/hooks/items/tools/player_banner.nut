// =========================================================================================
// Supportive Bros - Player Banner Hook
// =========================================================================================
// - Rally the Troops is now a native skill of the banner.
// - Adds pure-toggle Banner Posture system (starts in Resolute at combat start; switch
//   between Resolute, Aggressive, and Defensive for 3 AP, 10 Fat — stays active until switched).
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/items/tools/player_banner", function(q) {
	q.m.SB_Posture <- ::SupportiveBros.BannerPosture.Resolute;

	q.SB_getPosture <- function()
	{
		return this.m.SB_Posture;
	}

	q.SB_setPosture <- function( _posture )
	{
		this.m.SB_Posture = _posture;
		if (::Tactical.isActive() && !("State" in ::Tactical && ::Tactical.State.isBattleEnded()))
		{
			this.updateAllActors();
		}
	}

	q.onEquip = @(__original) function()
	{
		this.m.SB_Posture = ::SupportiveBros.BannerPosture.Resolute;
		__original();

		local actor = this.getContainer().getActor();

		// Grant Rally the Troops natively unless the actor already has it from the perk
		if (actor != null && !actor.getSkills().hasSkill("perk.rally_the_troops") && !actor.getSkills().hasSkill("actives.rally_the_troops"))
		{
			this.addSkill(::new("scripts/skills/actives/rally_the_troops"));
		}

		this.addSkill(::new("scripts/skills/actives/sb_banner_resolute_skill"));
		this.addSkill(::new("scripts/skills/actives/sb_banner_aggressive_skill"));
		this.addSkill(::new("scripts/skills/actives/sb_banner_defensive_skill"));
		this.addSkill(::new("scripts/skills/special/sb_banner_posture_tracker"));

		if (actor != null && actor.isPlacedOnMap())
		{
			this.updateAllActors();
		}
	}

	q.onUnequip = @(__original) function()
	{
		this.m.SB_Posture = ::SupportiveBros.BannerPosture.Resolute;
		__original();
	}

	q.onCombatStarted = @(__original) function()
	{
		__original();
		this.m.SB_Posture = ::SupportiveBros.BannerPosture.Resolute;
	}

	q.onCombatFinished = @(__original) function()
	{
		__original();
		this.m.SB_Posture = ::SupportiveBros.BannerPosture.Resolute;
	}
});
