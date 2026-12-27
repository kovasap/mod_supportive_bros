this.sb_reinvigorate_skill <- ::inherit("scripts/skills/skill", {
	m = {
		SB_IsMusicalSkill = true,
		APRestore = 6
	},
	function create()
	{
		this.m.ID = "actives.sb_reinvigorate";
		this.m.Name = "Reinvigorate";
		this.m.Description = "Play a brisk, uplifting tune to restore an adjacent ally's vigor and call them immediately back into the turn order.";
		this.m.Icon = "skills/sb_reinvigorate.png";
		this.m.IconDisabled = "skills/sb_reinvigorate_sw.png";
		this.m.Overlay = "status_effect_56";
		this.m.SoundOnUse = [
			"sounds/combat/sb_flute_reinvigorate_01.wav",
			"sounds/combat/sb_flute_reinvigorate_02.wav",
			"sounds/combat/sb_flute_reinvigorate_03.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.UtilityTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = true;
		this.m.IsTargetingActor = true;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.ActionPointCost = 7;
		this.m.FatigueCost = 25;
		this.m.MinRange = 1;
		this.m.MaxRange = 1;
		this.m.HD_UsableWhileEngagedInMelee = false;
	}

	function getTooltip()
	{
		local ret = this.skill.getDefaultUtilityTooltip();

		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/action_points.png",
				text = ::Reforged.Mod.Tooltips.parseString("Restore " + ::MSU.Text.colorPositive(this.m.APRestore) + " [Action Points|Concept.ActionPoints] to an adjacent allied character")
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/initiative.png",
				text = ::Reforged.Mod.Tooltips.parseString("If the target already ended their [turn|Concept.Turn], treat them as if they had [waited|Concept.Wait] instead and move them next in the turn order")
			},
			{
				id = 12,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("If the target [waited|Concept.Wait], remove the [$ $|Skill+hd_wait_effect] effect and move them next in the turn order")
			}
		]);

		return ret;
	}

	function onAfterUpdate( _properties )
	{
		if (this.getContainer().hasSkill("perk.sb_musical_mastery"))
		{
			this.m.FatigueCostMult *= 0.8;
		}
	}

	function onVerifyTarget( _originTile, _targetTile )
	{
		if (!this.skill.onVerifyTarget(_originTile, _targetTile))
		{
			return false;
		}

		local target = _targetTile.getEntity();
		local user = this.getContainer().getActor();
		if (target == null || target.getID() == user.getID())
		{
			return false;
		}

		if (!user.isAlliedWith(target) || target.getFaction() != user.getFaction())
		{
			return false;
		}

		if (!target.isAlive() || target.isDying() || target.isNonCombatant())
		{
			return false;
		}

		if (target.getMoraleState() == ::Const.MoraleState.Fleeing || target.getCurrentProperties().IsStunned)
		{
			return false;
		}

		return true;
	}

	function onUse( _user, _targetTile )
	{
		local target = _targetTile.getEntity();
		local tsb = ::Tactical.TurnSequenceBar;

		local inCurrent = false;
		foreach (e in tsb.m.CurrentEntities)
		{
			if (e.getID() == target.getID())
			{
				inCurrent = true;
				break;
			}
		}

		local hasPassedTurn = !inCurrent || target.m.IsTurnDone;
		local hasWaited = inCurrent && !target.m.IsTurnDone && (target.isWaitActionSpent() || target.getSkills().hasSkill("effects.hd_wait") || ("IsWaitingTurn" in target.m && target.m.IsWaitingTurn));

		if (hasPassedTurn)
		{
			// Make it as if they waited instead and place them next in the turn order
			target.m.IsTurnDone = false;
			target.m.IsTurnStarted = true;
			target.setWaitActionSpent(true);

			if ("IsWaitingTurn" in target.m)
			{
				target.m.IsWaitingTurn = false;
			}

			if (!target.getSkills().hasSkill("effects.hd_wait"))
			{
				target.getSkills().add(::new("scripts/skills/effects/hd_wait_effect"));
			}

			if (!inCurrent && tsb.m.CurrentEntities.len() >= 1)
			{
				tsb.m.CurrentEntities.insert(1, target);
				tsb.m.JSHandle.call("insertEntity", {
					id = target.getID(),
					index = 1
				});

				if (tsb.m.CurrentEntities.len() > tsb.m.MaxVisibleEntities)
				{
					local indexToRemove = ::Math.min(tsb.m.CurrentEntities.len() - 1, tsb.m.MaxVisibleEntities);
					tsb.m.JSHandle.asyncCall("removeEntity", tsb.m.CurrentEntities[indexToRemove].getID());
					tsb.m.LastRemoveTime = ::Time.getRealTimeF();
				}
			}
			else if (inCurrent)
			{
				tsb.moveEntityToFront(target.getID());
			}
		}
		else if (hasWaited)
		{
			// Remove waiting effect and move them next in the turn order
			target.getSkills().removeByID("effects.hd_wait");
			target.setWaitActionSpent(false);
			if ("IsWaitingTurn" in target.m)
			{
				target.m.IsWaitingTurn = false;
			}

			tsb.moveEntityToFront(target.getID());
		}

		// Regardless, restore 6 AP to the targeted brother
		target.setActionPoints(::Math.min(target.getActionPointsMax(), target.getActionPoints() + this.m.APRestore));
		target.getSkills().update();
		target.setDirty(true);
		tsb.updateEntity(target.getID());

		this.spawnIcon("status_effect_56", _targetTile);
		if (!target.isHiddenToPlayer())
		{
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(target) + " is reinvigorated by " + ::Const.UI.getColorizedEntityName(_user) + "'s flute");
		}

		local aoeRadius = 1 + ::SupportiveBros.getMusicalRadiusBonus(_user);
		::SupportiveBros.onMusicalSkillUsed(_user, this, [target], aoeRadius);
		return true;
	}
});
