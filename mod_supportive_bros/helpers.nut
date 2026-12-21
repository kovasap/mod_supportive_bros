// =========================================================================================
// Supportive Bros - Shared Gameplay Helpers
// =========================================================================================

// -----------------------------------------------------------------------------------------
// Musical Skills & Musician Perk Synergies
// -----------------------------------------------------------------------------------------
::SupportiveBros.MusicalSkillIDs <- {
	["actives.hd_battle_song"] = true,
	["actives.sb_energizing_earworm"] = true,
	["actives.drums_of_war"] = true,
	["actives.sb_reinvigorate"] = true,
	["actives.sb_distracting_dirge"] = true,
	["actives.sb_hasten"] = true,
	["actives.sb_horn_hold_steady"] = true,
	["actives.sb_horn_onslaught"] = true
};

::SupportiveBros.isMusicalSkill <- function( _skill )
{
	if (_skill == null) return false;
	if ("SB_IsMusicalSkill" in _skill.m && _skill.m.SB_IsMusicalSkill) return true;
	return _skill.getID() in ::SupportiveBros.MusicalSkillIDs;
};

::SupportiveBros.getMusicalRadiusBonus <- function( _actor )
{
	if (_actor == null || _actor.isNull()) return 0;
	return _actor.getSkills().hasSkill("perk.sb_musical_mastery") ? 1 : 0;
};

// Called whenever any musical item skill is executed.
// Handles Dancing Feet (+3 AP), Musical Mastery (random affected bro positive morale check),
// and Aggressive Song (negative morale check to enemies within AoE).
::SupportiveBros.onMusicalSkillUsed <- function( _user, _skill, _affectedAllies, _aoeRadius )
{
	if (_user == null || _user.isNull() || !_user.isAlive()) return;

	// T1: Dancing Feet - restore 3 AP on any musical item skill use
	if (_user.getSkills().hasSkill("perk.sb_dancing_feet"))
	{
		local oldAP = _user.getActionPoints();
		local newAP = ::Math.min(_user.getActionPointsMax(), oldAP + 3);
		if (newAP > oldAP)
		{
			_user.setActionPoints(newAP);
			_user.setDirty(true);
		}
	}

	// T4: War Song - grant +15 Melee Skill for 2 turns after playing any music
	if (_user.getSkills().hasSkill("perk.sb_war_song"))
	{
		local existing = _user.getSkills().getSkillByID("effects.sb_war_song");
		if (existing != null)
		{
			existing.reset();
		}
		else
		{
			_user.getSkills().add(::new("scripts/skills/effects/sb_war_song_effect"));
		}
	}

	// T5: Musical Mastery - positive morale check to one randomly selected affected brother
	if (_user.getSkills().hasSkill("perk.sb_musical_mastery") && _affectedAllies != null && _affectedAllies.len() > 0)
	{
		local candidates = [];
		foreach (ally in _affectedAllies)
		{
			if (ally != null && !ally.isNull() && ally.isAlive() && !ally.isDying()
				&& ally.getMoraleState() != ::Const.MoraleState.Ignore
				&& ally.getMoraleState() != ::Const.MoraleState.Fleeing)
			{
				candidates.push(ally);
			}
		}

		if (candidates.len() > 0)
		{
			local chosen = candidates[::Math.rand(0, candidates.len() - 1)];
			chosen.checkMorale(1, 0, ::Const.MoraleCheckType.Default);
		}
	}

	// T6: Aggressive Song - negative morale check to all enemies in the AoE of the song
	if (_user.getSkills().hasSkill("perk.sb_aggressive_song") && _aoeRadius > 0 && _user.isPlacedOnMap())
	{
		local myTile = _user.getTile();
		foreach (actor in ::Tactical.Entities.getAllInstancesAsArray())
		{
			if (actor == null || !actor.isAlive() || actor.isDying() || !actor.isPlacedOnMap()) continue;
			if (actor.isAlliedWith(_user)) continue;
			if (actor.getMoraleState() == ::Const.MoraleState.Ignore || actor.getMoraleState() == ::Const.MoraleState.Fleeing) continue;
			if (actor.getTile().getDistanceTo(myTile) > _aoeRadius) continue;

			actor.checkMorale(-1, 0, ::Const.MoraleCheckType.MentalAttack);
		}
	}
};

// -----------------------------------------------------------------------------------------
// Double Positive Morale Check (Banner Aggressive & Defensive Postures)
// -----------------------------------------------------------------------------------------
// Rolls 2 positive morale checks using vanilla/Reforged math. Only if BOTH pass does
// the actor go up a morale state (via checkMorale(1, 0) on the second check so all
// sprites, logs, and Reforged/Hardened hooks fire normally).
::SupportiveBros.rollDoublePositiveMoraleCheck <- function( _actor, _difficulty = 0, _type = ::Const.MoraleCheckType.Default )
{
	if (_actor == null || _actor.isNull() || !_actor.isAlive() || _actor.isDying() || !_actor.isPlacedOnMap())
	{
		return false;
	}

	local moraleState = _actor.getMoraleState();
	if (moraleState == ::Const.MoraleState.Ignore || moraleState == ::Const.MoraleState.Confident || moraleState == ::Const.MoraleState.Fleeing)
	{
		return false;
	}

	if (moraleState >= _actor.m.MaxMoraleState)
	{
		return false;
	}

	local myTile = _actor.getTile();
	if (_actor.isPlayerControlled() && (myTile.SquareCoords.X == 0 || myTile.SquareCoords.Y == 0 || myTile.SquareCoords.X == 31 || myTile.SquareCoords.Y == 31))
	{
		return false;
	}

	// First positive morale check (read-only roll matching vanilla + Reforged positive check math)
	local props = _actor.getCurrentProperties();
	local difficulty = _difficulty * props.MoraleEffectMult;
	local posBraveryAdd = ("PositiveMoraleCheckBravery" in props) ? props.PositiveMoraleCheckBravery[_type] : 0;
	local posBraveryMult = ("PositiveMoraleCheckBraveryMult" in props) ? props.PositiveMoraleCheckBraveryMult[_type] : 1.0;
	local bravery = (_actor.getBravery() + props.MoraleCheckBravery[_type] + posBraveryAdd) * props.MoraleCheckBraveryMult[_type] * posBraveryMult;

	local firstPassed = false;
	if (bravery > 500)
	{
		firstPassed = true;
	}
	else
	{
		local numOpponentsAdjacent = 0;
		local threatBonus = 0;

		for (local i = 0; i != 6; i++)
		{
			if (!myTile.hasNextTile(i)) continue;
			local tile = myTile.getNextTile(i);
			if (tile.IsOccupiedByActor && tile.getEntity().getMoraleState() != ::Const.MoraleState.Fleeing && !tile.getEntity().isAlliedWith(_actor))
			{
				numOpponentsAdjacent++;
				threatBonus += tile.getEntity().getCurrentProperties().Threat;
			}
		}

		local chance = ::Math.minf(95, bravery + difficulty - numOpponentsAdjacent * ::Const.Morale.OpponentsAdjacentMult - threatBonus);
		if (::Math.rand(1, 100) <= chance)
		{
			firstPassed = true;
		}
		else if (::Math.rand(1, 100) <= props.RerollMoraleChance && ::Math.rand(1, 100) <= chance)
		{
			firstPassed = true;
		}
	}

	if (!firstPassed)
	{
		return false;
	}

	// Second positive morale check: delegate to vanilla/Reforged/Hardened checkMorale(1, ...)
	return _actor.checkMorale(1, _difficulty, _type);
};

// -----------------------------------------------------------------------------------------
// Healer Perk: Removable Negative Status Effects
// -----------------------------------------------------------------------------------------
::SupportiveBros.HealableNegativeEffectIDs <- {
	// Vanilla DoTs, Poisons, Acid
	["effects.bleeding"] = true,
	["effects.goblin_poison"] = true,
	["effects.spider_poison"] = true,
	["effects.acid"] = true,
	["effects.lindwurm_acid"] = true,
	["effects.holy_water"] = true,

	// Vanilla Debuffs & CC
	["effects.dazed"] = true,
	["effects.staggered"] = true,
	["effects.distracted"] = true,
	["effects.debilitated"] = true,
	["effects.disarmed"] = true,
	["effects.stunned"] = true,
	["effects.shellshocked"] = true,
	["effects.chilled"] = true,
	["effects.overwhelmed"] = true,
	["effects.withered"] = true,
	["effects.horrified"] = true,
	["effects.sleeping"] = true,
	["effects.nightmare"] = true,
	["effects.charmed"] = true,
	["effects.hex_slave"] = true,
	["effects.insect_swarm"] = true,
	["effects.taunted"] = true,
	["effects.net"] = true,
	["effects.web"] = true,
	["effects.rooted"] = true,
	["effects.kraken_ensnare"] = true,
	["effects.serpent_ensnare"] = true,
	["effects.whipped"] = true,

	// Reforged Debuffs
	["effects.rf_arrow_to_the_knee_debuff"] = true,
	["effects.rf_barrow_chant_debuff"] = true,
	["effects.rf_bearded_blade"] = true,
	["effects.rf_between_the_eyes"] = true,
	["effects.rf_cheap_trick"] = true,
	["effects.rf_deep_impact"] = true,
	["effects.rf_dented_armor"] = true,
	["effects.rf_dismantled"] = true,
	["effects.rf_encumbrance"] = true,
	["effects.rf_frostbound"] = true,
	["effects.rf_grave_chill"] = true,
	["effects.rf_grieving_malaise"] = true,
	["effects.rf_hooked_shield"] = true,
	["effects.rf_numbness"] = true,
	["effects.rf_rattled"] = true,
	["effects.rf_sanguine_curse"] = true,
	["effects.rf_trip_artist"] = true,
	["effects.rf_unnerving_presence"] = true,
	["effects.rf_whimpering_veil"] = true,
	["effects.rf_worn_down"] = true,

	// Hardened Debuffs
	["effects.hd_cursed"] = true,
	["effects.hd_disrupted_flow"] = true,
	["effects.hd_grave_chill"] = true,
	["effects.hd_intoxication"] = true,
	["effects.hd_reload_disorientation"] = true,
	["effects.hd_wait"] = true,

	// Supportive Bros Debuffs
	["effects.sb_distracting_dirge"] = true
};

::SupportiveBros.isHealableNegativeStatus <- function( _skill )
{
	if (_skill == null || _skill.isGarbage()) return false;
	if (_skill.getID() in ::SupportiveBros.HealableNegativeEffectIDs) return true;
	if (_skill.isType(::Const.SkillType.DamageOverTime)) return true;
	return false;
};

// -----------------------------------------------------------------------------------------
// Master of Fire: Fire Skill Detection
// -----------------------------------------------------------------------------------------
::SupportiveBros.FireSkillIDs <- {
	["actives.ignite_firelance"] = true,
	["actives.fire_handgonne"] = true,
	["actives.throw_fire_bomb"] = true,
	["actives.rf_sling_fire_bomb"] = true,
	["actives.rf_flaming_arrows"] = true,
	["actives.hd_explode"] = true
};

::SupportiveBros.isFireSkill <- function( _skill )
{
	if (_skill == null) return false;
	if (_skill.getID() in ::SupportiveBros.FireSkillIDs) return true;
	if ("DamageType" in _skill.m && _skill.m.DamageType != null)
	{
		if (typeof _skill.m.DamageType == "integer" && _skill.m.DamageType == ::Const.Damage.DamageType.Burning)
		{
			return true;
		}
		if (typeof _skill.m.DamageType == "instance" && "contains" in _skill.m.DamageType && _skill.m.DamageType.contains(::Const.Damage.DamageType.Burning))
		{
			return true;
		}
	}
	if ("InjuriesOnBody" in _skill.m && (_skill.m.InjuriesOnBody == ::Const.Injury.BurningBody || _skill.m.InjuriesOnBody == ::Const.Injury.BurningAndPiercingBody || _skill.m.InjuriesOnBody == ::Const.Injury.Burning))
	{
		return true;
	}
	return false;
};

// -----------------------------------------------------------------------------------------
// Share Blood: Safe Dummy Enemy Target for Triggering On-Kill Perks
// -----------------------------------------------------------------------------------------
::SupportiveBros.createDummyKillTarget <- function( _forActor )
{
	local actorTile = _forActor.isPlacedOnMap() ? _forActor.getTile() : null;
	return {
		m = {
			ID = -999999
		},
		function getID() { return this.m.ID; }
		function getName() { return "Blood Sacrifice"; }
		function getKilledName() { return "Blood Sacrifice"; }
		function getFaction() { return ::Const.Faction.None; }
		function isAlliedWith( _other ) { return false; }
		function getXPValue() { return 0; }
		function isPlayerControlled() { return false; }
		function isPlacedOnMap() { return false; }
		function isAlive() { return false; }
		function isDying() { return true; }
		function getType() { return ::Const.EntityType.Dummy; }
		function getTile() { return actorTile; }
		function getCurrentProperties()
		{
			return {
				IsImmuneToBleeding = true
			};
		}
	};
};
