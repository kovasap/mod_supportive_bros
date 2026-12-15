this.sb_share_blood_skill <- ::inherit("scripts/skills/skill", {
	m = {
		SelfDamage = 20,
		BleedStacks = 2
	},
	function create()
	{
		this.m.ID = "actives.sb_share_blood";
		this.m.Name = "Share Blood";
		this.m.Description = "Draw your dagger across your own flesh and anoint the blades of adjacent brothers with blood, awakening their bloodlust as though they had just slain an enemy.";
		this.m.Icon = "skills/sb_share_blood.png";
		this.m.IconDisabled = "skills/sb_share_blood_sw.png";
		this.m.Overlay = "status_effect_01";
		this.m.SoundOnUse = [
			"sounds/combat/puncture_01.wav",
			"sounds/combat/puncture_02.wav",
			"sounds/combat/puncture_03.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.NonTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = false;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.IsWeaponSkill = true;
		this.m.ActionPointCost = 3;
		this.m.FatigueCost = 20;
	}

	function getTooltip()
	{
		local ret = this.skill.getDefaultUtilityTooltip();

		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Coats the weapons of all adjacent allies (and yourself) in blood as if they just scored a kill"
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/damage_dealt.png",
				text = "Triggers all on-kill perks and abilities (such as Killing Frenzy, Berserk, and Heartseeker) for adjacent allies and yourself"
			},
			{
				id = 12,
				type = "text",
				icon = "ui/icons/health.png",
				text = ::Reforged.Mod.Tooltips.parseString("Suffer " + ::MSU.Text.colorNegative(this.m.SelfDamage) + " [Hitpoint|Concept.Hitpoints] damage and gain " + ::MSU.Text.colorNegative(this.m.BleedStacks) + " stacks of [$ $|Skill+bleeding_effect]")
			}
		]);

		return ret;
	}

	function SB_triggerOnKillForBro( _bro, _isSelf )
	{
		if (_bro == null || _bro.isNull() || !_bro.isAlive() || _bro.isDying()) return;

		// Coat weapon and bro in blood
		_bro.addBloodied();
		local mainhand = _bro.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
		if (mainhand != null && mainhand.isItemType(::Const.Items.ItemType.Weapon))
		{
			mainhand.setBloodied(true);
		}

		// Trigger all on-kill perks/abilities via a safe non-XP dummy enemy
		local dummyTarget = ::SupportiveBros.createDummyKillTarget(_bro);
		_bro.getSkills().onTargetKilled(dummyTarget, this);

		// Vanilla perk_berserk only activates on the currently active entity.
		// For adjacent allies who have unspent Berserk, apply Berserk's +4 AP cleanly!
		if (!_isSelf)
		{
			local berserk = _bro.getSkills().getSkillByID("perk.berserk");
			if (berserk != null && !berserk.m.IsSpent)
			{
				berserk.m.IsSpent = true;
				if (_bro.isTurnStarted() && !_bro.isTurnDone())
				{
					_bro.setActionPoints(::Math.min(_bro.getActionPointsMax(), _bro.getActionPoints() + 4));
					_bro.setDirty(true);
					this.spawnIcon("perk_35", _bro.getTile());
				}
				else
				{
					_bro.getSkills().add(::new("scripts/skills/effects/sb_blood_berserk_effect"));
					this.spawnIcon("perk_35", _bro.getTile());
				}
			}
		}

		_bro.getSkills().update();
	}

	function onUse( _user, _targetTile )
	{
		local myTile = _user.getTile();

		// Collect adjacent allies before self-damage in case sacrifice is fatal
		local adjacentAllies = [];
		for (local i = 0; i < 6; i++)
		{
			if (!myTile.hasNextTile(i)) continue;
			local tile = myTile.getNextTile(i);
			if (!tile.IsOccupiedByActor) continue;
			local ally = tile.getEntity();
			if (ally != null && ally.isAlive() && !ally.isDying() && ally.isAlliedWith(_user) && ally.getID() != _user.getID())
			{
				adjacentAllies.push(ally);
			}
		}

		// Deal 20 direct HP damage to self
		local hitInfo = clone ::Const.Tactical.HitInfo;
		hitInfo.DamageRegular = this.m.SelfDamage;
		hitInfo.DamageDirect = 1.0;
		hitInfo.DamageArmor = 0;
		hitInfo.BodyPart = ::Const.BodyPart.Body;
		hitInfo.BodyDamageMult = 1.0;
		hitInfo.FatalityChanceMult = 0.0;
		_user.onDamageReceived(_user, this, hitInfo);

		// Apply 2 stacks of bleeding to self if still alive
		if (_user.isAlive() && !_user.isDying() && !_user.getCurrentProperties().IsImmuneToBleeding)
		{
			for (local i = 0; i < this.m.BleedStacks; i++)
			{
				_user.getSkills().add(::new("scripts/skills/effects/bleeding_effect"));
			}
		}

		// Coat adjacent brothers' weapons in blood & trigger their on-kill perks/abilities
		foreach (ally in adjacentAllies)
		{
			this.SB_triggerOnKillForBro(ally, false);
		}

		// Coat self's weapon & trigger own on-kill perks/abilities if still alive
		if (_user.isAlive() && !_user.isDying())
		{
			this.SB_triggerOnKillForBro(_user, true);
		}

		if (!_user.isHiddenToPlayer())
		{
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " shares blood with nearby brothers!");
		}

		return true;
	}
});
