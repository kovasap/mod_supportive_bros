// =========================================================================================
// Supportive Bros - Fire Tile Damage Hook (Master of Fire Injury Chance)
// =========================================================================================
// When a fire tile was created by a character with Master of Fire (SB_MasterOfFire == true),
// burning damage from that tile has a 33% lower threshold to inflict injuries.
// =========================================================================================

local origOnApplyFire = ::Const.Tactical.Common.onApplyFire;

::Const.Tactical.Common.onApplyFire = function( _tile, _entity )
{
	local isMasterFire = ::SupportiveBros.Temp.MasterOfFireActive
		|| (_tile != null && _tile.Properties.Effect != null && ("SB_MasterOfFire" in _tile.Properties.Effect) && _tile.Properties.Effect.SB_MasterOfFire);

	if (!isMasterFire)
	{
		return origOnApplyFire(_tile, _entity);
	}

	if (_entity.getCurrentProperties().IsImmuneToFire) return;

	::Tactical.spawnIconEffect("status_effect_116", _tile, ::Const.Tactical.Settings.SkillIconOffsetX, ::Const.Tactical.Settings.SkillIconOffsetY, ::Const.Tactical.Settings.SkillIconScale, ::Const.Tactical.Settings.SkillIconFadeInDuration, ::Const.Tactical.Settings.SkillIconStayDuration, ::Const.Tactical.Settings.SkillIconFadeOutDuration, ::Const.Tactical.Settings.SkillIconMovement);
	local sounds = [
		"sounds/combat/dlc6/status_on_fire_01.wav",
		"sounds/combat/dlc6/status_on_fire_02.wav",
		"sounds/combat/dlc6/status_on_fire_03.wav"
	];
	::Sound.play(sounds[::Math.rand(0, sounds.len() - 1)], ::Const.Sound.Volume.Actor, _entity.getPos());
	local damageMult = _entity.getCurrentProperties().DamageReceivedFireMult;
	local damage = ::Math.rand(15, 30);
	local hitInfo = clone ::Const.Tactical.HitInfo;
	hitInfo.DamageRegular = damage * damageMult;
	hitInfo.DamageArmor = damage;
	hitInfo.DamageDirect = 0.1;
	hitInfo.DamageType = ::Const.Damage.DamageType.Burning;
	hitInfo.BodyPart = ::Const.BodyPart.Body;
	hitInfo.BodyDamageMult = 1.0;
	hitInfo.FatalityChanceMult = 0.0;
	hitInfo.Injuries = ::Const.Injury.Burning;
	hitInfo.InjuryThresholdMult = 0.67;
	hitInfo.IsPlayingArmorSound = false;
	_entity.onDamageReceived(_entity, null, hitInfo);

	if ((!_entity.isAlive() || _entity.isDying()) && !_entity.isPlayerControlled() && (_tile.Properties.Effect == null || _tile.Properties.Effect.IsByPlayer))
	{
		::updateAchievement("BurnThemAll", 1, 1);
	}
};
