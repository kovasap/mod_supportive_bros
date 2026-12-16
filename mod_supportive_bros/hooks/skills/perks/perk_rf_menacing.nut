// =========================================================================================
// Supportive Bros - Menacing Perk Hook
// =========================================================================================
// Keeps adjacent enemies' Menaced (-15 Melee Skill while morale < Steady)
// effect refreshed immediately whenever a Menacing character moves, starts combat, or dies.
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/skills/perks/perk_rf_menacing", function(q) {
	q.SB_refreshOpponents <- function()
	{
		if (!::Tactical.isActive() || (("State" in ::Tactical) && ::Tactical.State.isBattleEnded()))
		{
			return;
		}

		local actor = this.getContainer().getActor();
		if (actor == null) return;

		foreach (other in ::Tactical.Entities.getAllInstancesAsArray())
		{
			if (other == null || !other.isAlive() || other.isDying() || !other.isPlacedOnMap()) continue;
			if (other.isAlliedWith(actor)) continue;
			other.getSkills().update();
		}
	}

	q.onCombatStarted = @(__original) function()
	{
		__original();
		this.SB_refreshOpponents();
	}

	q.onMovementFinished <- function()
	{
		this.SB_refreshOpponents();
	}

	q.onDeath = @(__original) function( _fatalityType )
	{
		__original(_fatalityType);
		this.SB_refreshOpponents();
	}
});
