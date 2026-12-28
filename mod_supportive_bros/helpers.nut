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

::SupportiveBros.InstrumentBagSkills <- {
	["weapon.lute"] = [
		{ ID = "actives.hd_battle_song", Script = "scripts/skills/actives/hd_battle_song_skill" },
		{ ID = "actives.sb_energizing_earworm", Script = "scripts/skills/actives/sb_energizing_earworm_skill" }
	],
	["weapon.sb_flute"] = [
		{ ID = "actives.sb_reinvigorate", Script = "scripts/skills/actives/sb_reinvigorate_skill" },
		{ ID = "actives.sb_distracting_dirge", Script = "scripts/skills/actives/sb_distracting_dirge_skill" }
	],
	["weapon.barbarian_drum"] = [
		{ ID = "actives.drums_of_war", Script = "scripts/skills/actives/drums_of_war_skill" },
		{ ID = "actives.sb_hasten", Script = "scripts/skills/actives/sb_hasten_skill" }
	],
	["weapon.sb_horn"] = [
		{ ID = "actives.sb_horn_hold_steady", Script = "scripts/skills/actives/sb_horn_hold_steady_skill" },
		{ ID = "actives.sb_horn_onslaught", Script = "scripts/skills/actives/sb_horn_onslaught_skill" }
	]
};

// Re-derives an actor's Weapon / Shield appearance cleanly from their currently equipped items.
::SupportiveBros.restoreEquippedWeaponAppearance <- function( _actor )
{
	if (_actor == null || _actor.isNull() || !_actor.isAlive() || _actor.isDying()) return;
	local items = _actor.getItems();
	if (items == null) return;
	local app = items.getAppearance();
	if (app == null) return;

	app.Weapon = "";
	app.TwoHanded = false;
	app.Shield = "";

	local mh = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
	if (mh != null)
	{
		mh.updateAppearance();
		if (("ShowArmamentIcon" in mh.m) && mh.m.ShowArmamentIcon && ("IsBloodied" in mh.m) && mh.m.IsBloodied && ("ArmamentIcon" in mh.m) && ::doesBrushExist(mh.m.ArmamentIcon + "_bloodied"))
		{
			app.Weapon = mh.m.ArmamentIcon + "_bloodied";
		}
	}

	local oh = items.getItemAtSlot(::Const.ItemSlot.Offhand);
	if (oh != null)
	{
		oh.updateAppearance();
	}

	items.updateAppearance();
};

// Briefly swaps the actor's held tactical sprite to the bagged instrument while playing,
// then restores their actually equipped weapon/shield after the song animation finishes.
::SupportiveBros.playBagInstrumentSwapVisual <- function( _user, _skill )
{
	if (_user == null || _user.isNull() || !_user.isAlive() || _user.isDying()) return;
	if (!_user.isPlacedOnMap() || _user.isHiddenToPlayer()) return;
	if (_skill == null) return;

	local item = _skill.getItem();
	if (item == null || item.isNull()) return;
	if (item.getCurrentSlotType() != ::Const.ItemSlot.Bag) return;

	local instIcon = ("ArmamentIcon" in item.m) ? item.m.ArmamentIcon : "";
	if (instIcon == "" || !::doesBrushExist(instIcon)) return;

	local items = _user.getItems();
	if (items == null) return;
	local app = items.getAppearance();
	if (app == null) return;

	if (!("SB_VisualSwapToken" in _user.m))
	{
		_user.m.SB_VisualSwapToken <- 0;
	}
	_user.m.SB_VisualSwapToken++;
	local token = _user.m.SB_VisualSwapToken;

	local isTwoHanded = item.getBlockedSlotType() != null;
	app.Weapon = instIcon;
	app.TwoHanded = isTwoHanded;
	app.LowerWeapon = false;
	if (isTwoHanded)
	{
		app.Shield = "";
	}
	items.updateAppearance();

	local actorRef = ::WeakTableRef(_user);
	::Time.scheduleEvent(::TimeUnit.Virtual, 950, function( _tag ) {
		if (_tag.Actor == null || _tag.Actor.isNull()) return;
		local a = _tag.Actor.get();
		if (a == null || !a.isAlive() || a.isDying()) return;
		if (!("SB_VisualSwapToken" in a.m) || a.m.SB_VisualSwapToken != _tag.Token) return;
		::SupportiveBros.restoreEquippedWeaponAppearance(a);
	}, {
		Actor = actorRef,
		Token = token
	});
};

// Called whenever any musical item skill is executed.
// Handles One Man Band visual swap, Dancing Feet (+3 AP), War Song (+15 MAtk),
// Musical Mastery (random affected bro positive morale check),
// and Aggressive Song (negative morale check to up to 2 random enemies within AoE).
::SupportiveBros.onMusicalSkillUsed <- function( _user, _skill, _affectedAllies, _aoeRadius )
{
	if (_user == null || _user.isNull() || !_user.isAlive()) return;

	// T5: One Man Band - briefly swap visual appearance to the bagged instrument
	::SupportiveBros.playBagInstrumentSwapVisual(_user, _skill);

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

	// T6: Musical Mastery - positive morale check to one randomly selected affected brother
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

	// T7: Aggressive Song - negative morale check to up to 2 randomly selected enemies in the AoE
	if (_user.getSkills().hasSkill("perk.sb_aggressive_song") && _aoeRadius > 0 && _user.isPlacedOnMap())
	{
		local myTile = _user.getTile();
		local candidates = [];
		foreach (actor in ::Tactical.Entities.getAllInstancesAsArray())
		{
			if (actor == null || !actor.isAlive() || actor.isDying() || !actor.isPlacedOnMap()) continue;
			if (actor.isAlliedWith(_user)) continue;
			if (actor.getMoraleState() == ::Const.MoraleState.Ignore || actor.getMoraleState() == ::Const.MoraleState.Fleeing) continue;
			if (actor.getTile().getDistanceTo(myTile) > _aoeRadius) continue;

			candidates.push(actor);
		}

		local maxTargets = 2;
		while (candidates.len() > 0 && maxTargets > 0)
		{
			local idx = ::Math.rand(0, candidates.len() - 1);
			local target = candidates[idx];
			candidates.remove(idx);
			target.checkMorale(-1, 0, ::Const.MoraleCheckType.MentalAttack);
			maxTargets--;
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
// Medicinally Treated Bandages: Curable Bleeding and Acid Effects (Poison cured by Antidote)
// -----------------------------------------------------------------------------------------
::SupportiveBros.BattleMedicCurableEffectIDs <- {
	["effects.bleeding"] = true,
	["effects.acid"] = true,
	["effects.lindwurm_acid"] = true
};

::SupportiveBros.isBattleMedicCurable <- function( _skill )
{
	if (_skill == null || _skill.isGarbage()) return false;
	return _skill.getID() in ::SupportiveBros.BattleMedicCurableEffectIDs;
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
// Refillable Consumables Helpers
// -----------------------------------------------------------------------------------------
::SupportiveBros.formatRefillCostString <- function( _meds, _tools, _ammo )
{
	local parts = [];
	if (_meds > 0) parts.push(::MSU.Text.colorPositive("" + _meds) + " Medical Supplies");
	if (_tools > 0) parts.push(::MSU.Text.colorPositive("" + _tools) + " Tools");
	if (_ammo > 0) parts.push(::MSU.Text.colorPositive("" + _ammo) + " Ammunition");
	if (parts.len() == 0) return "no supplies";
	if (parts.len() == 1) return parts[0];
	if (parts.len() == 2) return parts[0] + " and " + parts[1];
	return parts[0] + ", " + parts[1] + ", and " + parts[2];
};

::SupportiveBros.findChargedConsumable <- function( _actor, _itemID, _preferredItem = null )
{
	if (_preferredItem != null && !_preferredItem.isNull() && _preferredItem.getID() == _itemID && _preferredItem.m.Condition >= 1.0)
	{
		return _preferredItem;
	}

	if (_actor == null || _actor.isNull()) return null;
	local items = _actor.getItems();
	if (items == null) return null;

	foreach (item in items.getAllItems())
	{
		if (item != null && item.getID() == _itemID && item.m.Condition >= 1.0)
		{
			return item;
		}
	}

	return null;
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
