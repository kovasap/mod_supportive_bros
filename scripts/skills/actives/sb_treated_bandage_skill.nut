// =========================================================================================
// Supportive Bros - Use Treated Bandages Active Skill
// =========================================================================================
// Granted by Medicinally Treated Bandages. Restores 15 HP, cures Bleeding, Poison, and Acid
// effects, and treats temporary injuries received within the last 2 rounds.
// With Battle Medic (perk.sb_healer): costs 2 AP and usable while self/target are in melee.
// =========================================================================================

this.sb_treated_bandage_skill <- ::inherit("scripts/skills/skill", {
	m = {
		TreatableRoundWindow = 2,
		HealAmount = 15
	},

	function create()
	{
		this.m.ID = "actives.sb_treated_bandage";
		this.m.Name = "Use Treated Bandages";
		this.m.Description = "Apply medicinally treated bandages to yourself or an adjacent ally, restoring 15 Hitpoints, curing Bleeding and Acid effects, and treating fresh temporary injuries.";
		this.m.Icon = "skills/sb_treated_bandage.png";
		this.m.IconDisabled = "skills/sb_treated_bandage_sw.png";
		this.m.Overlay = "active_105";
		this.m.SoundOnUse = [
			"sounds/combat/first_aid_01.wav",
			"sounds/combat/first_aid_02.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.Any;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = true;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.IsUsingHitchance = false;
		this.m.ActionPointCost = 6;
		this.m.FatigueCost = 5;
		this.m.MinRange = 0;
		this.m.MaxRange = 1;
		this.m.HD_UsableWhileEngagedInMelee = false;
	}

	function onAfterUpdate( _properties )
	{
		if (this.getContainer().hasSkill("perk.sb_healer"))
		{
			this.m.ActionPointCost = 2;
			this.m.HD_UsableWhileEngagedInMelee = true;
		}
		else
		{
			this.m.HD_UsableWhileEngagedInMelee = false;
		}
	}

	function isUsable()
	{
		if (!::Tactical.isActive()) return false;
		if (!this.skill.isUsable()) return false;
		local actor = this.getContainer().getActor();
		return ::SupportiveBros.findChargedConsumable(actor, "accessory.sb_treated_bandage", this.getItem()) != null;
	}

	function getCursorForTile( _tile )
	{
		return ::Const.UI.Cursor.Bandage;
	}

	function getTooltip()
	{
		local ret = this.skill.getDefaultUtilityTooltip();
		local isMedic = this.getContainer().hasSkill("perk.sb_healer");
		local targetDesc = isMedic
			? "Target yourself or an adjacent ally (even while [Engaged in Melee|Concept.ZoneOfControl]) to restore "
			: "Target yourself or an adjacent ally who is not [Engaged in Melee|Concept.ZoneOfControl] to restore ";

		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/health.png",
				text = ::Reforged.Mod.Tooltips.parseString(targetDesc + ::MSU.Text.colorPositive("" + this.m.HealAmount) + " [Hitpoints|Concept.Hitpoints]")
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Cure [$ $|Skill+bleeding_effect] and Acid effects, and treat any [Injuries|Concept.InjuryTemporary] received within the last " + ::MSU.Text.colorPositive(this.m.TreatableRoundWindow) + " rounds")
			}
		]);

		local actor = this.getContainer().getActor();
		if (::SupportiveBros.findChargedConsumable(actor, "accessory.sb_treated_bandage", this.getItem()) == null)
		{
			ret.push({
				id = 45,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Empty — will be refilled after battle")
			});
		}

		return ret;
	}

	function hasTreatableEffects( _target )
	{
		if (_target.getHitpoints() < _target.getHitpointsMax())
		{
			return true;
		}

		foreach (skill in _target.getSkills().m.Skills)
		{
			if (::SupportiveBros.isBattleMedicCurable(skill))
			{
				return true;
			}

			if (skill.isType(::Const.SkillType.TemporaryInjury) && skill.isFresh() && !skill.isTreated())
			{
				local roundsSinceAdded = ::Tactical.TurnSequenceBar.getCurrentRound() - skill.m.RoundAdded;
				if (roundsSinceAdded <= this.m.TreatableRoundWindow)
				{
					return true;
				}
			}
		}

		return false;
	}

	function onVerifyTarget( _originTile, _targetTile )
	{
		if (!this.skill.onVerifyTarget(_originTile, _targetTile)) return false;

		local target = _targetTile.getEntity();
		if (target == null || !this.getContainer().getActor().isAlliedWith(target)) return false;
		if (!this.getContainer().hasSkill("perk.sb_healer") && target.HD_isEngagedInMelee()) return false;
		if (!this.hasTreatableEffects(target)) return false;

		return true;
	}

	function onUse( _user, _targetTile )
	{
		this.spawnIcon("perk_55", _targetTile);
		local target = _targetTile.getEntity();

		foreach (skill in target.getSkills().m.Skills)
		{
			if (::SupportiveBros.isBattleMedicCurable(skill))
			{
				skill.removeSelf();
			}
			else if (skill.isType(::Const.SkillType.TemporaryInjury) && skill.isFresh() && !skill.isTreated())
			{
				local roundsSinceAdded = ::Tactical.TurnSequenceBar.getCurrentRound() - skill.m.RoundAdded;
				if (roundsSinceAdded <= this.m.TreatableRoundWindow)
				{
					skill.setTreated(true);
					::World.Statistics.getFlags().increment("InjuriesTreatedWithBandage");
				}
			}
		}

		local healAmount = ::Math.min(this.m.HealAmount, target.getHitpointsMax() - target.getHitpoints());
		if (healAmount > 0)
		{
			target.setHitpoints(target.getHitpoints() + healAmount);
			target.onUpdateInjuryLayer();
			if (!target.isHiddenToPlayer())
			{
				::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " heals " + ::Const.UI.getColorizedEntityName(target) + " for " + healAmount + " hitpoints with Medicinally Treated Bandages");
			}
		}

		target.getSkills().update();

		local bandage = ::SupportiveBros.findChargedConsumable(_user, "accessory.sb_treated_bandage", this.getItem());
		if (bandage != null && !bandage.isNull())
		{
			if (_user.isPlayerControlled() && ("SB_consumeUse" in bandage))
			{
				bandage.SB_consumeUse();
			}
			else
			{
				bandage.removeSelf();
			}
		}

		this.updateAchievement("FirstAid", 1, 1);
		return true;
	}
});
