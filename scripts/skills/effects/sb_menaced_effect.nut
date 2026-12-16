// =========================================================================================
// Supportive Bros - Menaced Status Effect
// =========================================================================================
// Attached to all tactical actors. Automatically activates (and shows its icon/tooltip)
// whenever the actor's morale is below Steady (Wavering, Breaking, or Fleeing) and they
// are adjacent to a living, non-fleeing, non-stunned enemy with the Menacing perk.
// =========================================================================================

this.sb_menaced_effect <- ::inherit("scripts/skills/skill", {
	m = {
		MeleeSkillPenalty = -15
	},
	function create()
	{
		this.m.ID = "effects.sb_menaced";
		this.m.Name = "Menaced";
		this.m.Description = "Already shaken, this character's hands tremble in the presence of a menacing foe.";
		this.m.Icon = "ui/perks/perk_rf_menacing.png";
		this.m.IconMini = "status_effect_02_mini";
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.Order = ::Const.SkillOrder.Last;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = true;
		this.m.IsSerialized = false;
	}

	function getTooltip()
	{
		return [
			{
				id = 1,
				type = "title",
				text = this.getName()
			},
			{
				id = 2,
				type = "description",
				text = this.getDescription()
			},
			{
				id = 10,
				type = "text",
				icon = "ui/icons/melee_skill.png",
				text = "[color=" + ::Const.UI.Color.NegativeValue + "]" + this.m.MeleeSkillPenalty + "[/color] Melee Skill"
			}
		];
	}

	function isMenaced()
	{
		local actor = this.getContainer().getActor();
		if (actor == null || !actor.isAlive() || actor.isDying() || !actor.isPlacedOnMap())
		{
			return false;
		}

		if (("State" in ::Tactical) && ::Tactical.State.isBattleEnded())
		{
			return false;
		}

		// Only applies while morale is strictly below Steady (Wavering, Breaking, Fleeing; excludes Ignore)
		if (actor.getMoraleState() >= ::Const.MoraleState.Steady)
		{
			return false;
		}

		local myTile = actor.getTile();
		for (local i = 0; i < 6; i++)
		{
			if (!myTile.hasNextTile(i)) continue;
			local tile = myTile.getNextTile(i);
			if (!tile.IsOccupiedByActor) continue;

			local other = tile.getEntity();
			if (other == null || !other.isAlive() || other.isDying()) continue;
			if (other.isAlliedWith(actor)) continue;
			if (other.getMoraleState() == ::Const.MoraleState.Fleeing) continue;
			if (other.getCurrentProperties().IsStunned) continue;

			if (other.getSkills().hasSkill("perk.rf_menacing"))
			{
				return true;
			}
		}

		return false;
	}

	function onUpdate( _properties )
	{
		if (this.isMenaced())
		{
			this.m.IsHidden = false;
			_properties.MeleeSkill += this.m.MeleeSkillPenalty;
		}
		else
		{
			this.m.IsHidden = true;
		}
	}

	function onCombatFinished()
	{
		this.m.IsHidden = true;
		this.skill.onCombatFinished();
	}
});
