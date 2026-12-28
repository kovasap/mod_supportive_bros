// =========================================================================================
// Supportive Bros - Stacking Poisons (Spider Poison & Goblin Poison)
// =========================================================================================
// Makes both Spider Poison (Webknechts & Poisoned Oil) and Goblin Poison (Goblin Ambushers
// & Goblin Poison weapon coats) stack on repeated qualifying hits instead of merely
// resetting duration. (Both effects already have IsStacking = true in vanilla/Hardened.)
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/skills/racial/spider_racial", function(q) {
	q.onTargetHit = @() function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		if (_targetEntity.getCurrentProperties().IsImmuneToPoison || _damageInflictedHitpoints < ::Const.Combat.PoisonEffectMinDamage || _targetEntity.getHitpoints() <= 0)
		{
			return;
		}

		if (!_targetEntity.isAlive())
		{
			return;
		}

		if (_targetEntity.getFlags().has("undead"))
		{
			return;
		}

		if (!_targetEntity.isHiddenToPlayer())
		{
			if (this.m.SoundOnUse.len() != 0)
			{
				::Sound.play(this.m.SoundOnUse[::Math.rand(0, this.m.SoundOnUse.len() - 1)], ::Const.Sound.Volume.RacialEffect * 1.5, _targetEntity.getPos());
			}

			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_targetEntity) + " is poisoned");
		}

		this.spawnIcon("status_effect_54", _targetEntity.getTile());
		_targetEntity.getSkills().add(::new("scripts/skills/effects/spider_poison_effect"));
	}
});

::SupportiveBros.HooksMod.hook("scripts/skills/racial/goblin_ambusher_racial", function(q) {
	q.onTargetHit = @() function( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		if (_targetEntity.getCurrentProperties().IsImmuneToPoison || _damageInflictedHitpoints < ::Const.Combat.PoisonEffectMinDamage || _targetEntity.getHitpoints() <= 0)
		{
			return;
		}

		if (!_targetEntity.isAlive())
		{
			return;
		}

		if (_targetEntity.getFlags().has("undead"))
		{
			return;
		}

		if (!_targetEntity.isHiddenToPlayer())
		{
			if (this.m.SoundOnUse.len() != 0)
			{
				::Sound.play(this.m.SoundOnUse[::Math.rand(0, this.m.SoundOnUse.len() - 1)], ::Const.Sound.Volume.RacialEffect * 1.5, _targetEntity.getPos());
			}

			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_targetEntity) + " is poisoned");
		}

		this.spawnIcon("status_effect_54", _targetEntity.getTile());
		_targetEntity.getSkills().add(::new("scripts/skills/effects/goblin_poison_effect"));
	}
});

::SupportiveBros.HooksMod.hook("scripts/skills/effects/poison_coat_effect", function(q) {
	q.inflictPoison = @() function( _targetEntity )
	{
		if (!_targetEntity.isHiddenToPlayer())
		{
			if (this.m.SoundOnUse.len() != 0)
			{
				::Sound.play(::MSU.Array.rand(this.m.SoundOnUse), ::Const.Sound.Volume.RacialEffect, _targetEntity.getPos());
			}

			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_targetEntity) + " is poisoned");
		}

		_targetEntity.getSkills().add(::new("scripts/skills/effects/goblin_poison_effect"));
	}
});
