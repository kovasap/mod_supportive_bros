// =========================================================================================
// Supportive Bros - Existing Musical Skill Hooks (Lute & Drums of War)
// =========================================================================================
// Integrates Hardened's Play Battle Song (Lute) and Drums of War (Barbarian Drum) with the
// Musician perk group:
//   - Dancing Feet: +3 AP on use
//   - Musical Mastery: -20% Fatigue, +1 AoE radius, positive morale check on random affected bro
//   - Aggressive Song: negative morale check to all enemies within AoE
// Without Musician perks, both skills behave identically to Hardened.
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/skills/actives/hd_battle_song_skill", function(q) {
	q.m.SB_IsMusicalSkill <- true;

	q.SB_getEffectiveRadius <- function()
	{
		return this.m.HD_Radius + ::SupportiveBros.getMusicalRadiusBonus(this.getContainer().getActor());
	}

	q.onAfterUpdate = @(__original) function( _properties )
	{
		__original(_properties);
		if (this.getContainer().hasSkill("perk.sb_musical_mastery"))
		{
			this.m.FatigueCostMult *= 0.8;
		}
	}

	q.getTooltip = @() function()
	{
		local ret = this.skill.getDefaultUtilityTooltip();
		local radius = this.SB_getEffectiveRadius();

		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/bravery.png",
				text = ::Reforged.Mod.Tooltips.parseString("Grant a stacking [$ $|Skill+hd_inspired_by_song_effect] effect to all allies within " + ::MSU.Text.colorPositive(radius) + " tiles adding " + ::MSU.Text.colorizePct(this.m.ResolveBonusPct) + " (" + ::MSU.Text.colorizeValue(this.getBonus()) + ") of your current [$ $|Concept.Bravery] to them")
			},
			{
				id = 20,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Does not affect allies who are currently inspired by someone else\'s song"
			}
		]);

		return ret;
	}

	q.onUse = @() function( _user, _targetTile )
	{
		local radius = this.SB_getEffectiveRadius();
		local affectedAllies = [];

		foreach (ally in ::Tactical.Entities.getInstancesOfFaction(_user.getFaction()))
		{
			if (ally.getTile().getDistanceTo(_user.getTile()) > radius) continue;
			if (ally.getID() == _user.getID()) continue;

			local existingSkill = ally.getSkills().getSkillByID("effects.rf_inspired_by_song");
			if (existingSkill == null)
			{
				local effect = ::new("scripts/skills/effects/hd_inspired_by_song_effect");
				effect.init(_user, this.getBonus());
				ally.getSkills().add(effect);
				affectedAllies.push(ally);
			}
			else if (existingSkill.m.Musician.getID() == _user.getID())
			{
				existingSkill.increaseBonus(this.getBonus());
				affectedAllies.push(ally);
			}
		}

		::SupportiveBros.onMusicalSkillUsed(_user, this, affectedAllies, radius);
		return true;
	}
});

::SupportiveBros.HooksMod.hook("scripts/skills/actives/drums_of_war_skill", function(q) {
	q.m.SB_IsMusicalSkill <- true;

	q.onAfterUpdate = @(__original) function( _properties )
	{
		__original(_properties);
		if (this.getContainer().hasSkill("perk.sb_musical_mastery"))
		{
			this.m.FatigueCostMult *= 0.8;
			this.m.HD_Radius += 1;
		}
	}

	q.onUse = @(__original) function( _user, _targetTile )
	{
		local radius = this.m.HD_Radius;
		local affectedAllies = this.HD_getAlliesInRange();
		local ret = __original(_user, _targetTile);
		::SupportiveBros.onMusicalSkillUsed(_user, this, affectedAllies, radius);
		return ret;
	}
});
