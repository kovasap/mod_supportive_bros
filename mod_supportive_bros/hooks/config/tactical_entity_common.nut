// =========================================================================================
// Supportive Bros - Fire Tile Damage Hook (Master of Fire Injury & Friendly-Fire Protection)
// =========================================================================================
// When a fire tile was created by a character with Master of Fire (SB_MasterOfFire == true):
//   - Enemies suffer a 33% lower threshold to receive burn injuries.
//   - Friendly brothers caught in the flames take 50% less fire damage and suffer no injuries.
// =========================================================================================

local origOnApplyFire = ::Const.Tactical.Common.onApplyFire;

::Const.Tactical.Common.onApplyFire = function( _tile, _entity )
{
	local tileEffect = (_tile != null) ? _tile.Properties.Effect : null;
	local isMasterFire = ::SupportiveBros.Temp.MasterOfFireActive
		|| (tileEffect != null && ("SB_MasterOfFire" in tileEffect) && tileEffect.SB_MasterOfFire);

	if (!isMasterFire)
	{
		return origOnApplyFire(_tile, _entity);
	}

	if (_entity.getCurrentProperties().IsImmuneToFire) return;

	local masterFaction = ::SupportiveBros.Temp.MasterOfFireFaction;
	if (masterFaction == null && tileEffect != null && ("SB_MasterOfFireFaction" in tileEffect))
	{
		masterFaction = tileEffect.SB_MasterOfFireFaction;
	}

	local isFriendly = false;
	if (masterFaction != null)
	{
		isFriendly = (_entity.getFaction() == masterFaction) || ::World.FactionManager.isAllied(_entity.getFaction(), masterFaction);
	}
	else if (tileEffect != null && tileEffect.IsByPlayer)
	{
		isFriendly = _entity.isPlayerControlled() || _entity.getFaction() == ::Const.Faction.PlayerAnimals;
	}

	::Tactical.spawnIconEffect("status_effect_116", _tile, ::Const.Tactical.Settings.SkillIconOffsetX, ::Const.Tactical.Settings.SkillIconOffsetY, ::Const.Tactical.Settings.SkillIconScale, ::Const.Tactical.Settings.SkillIconFadeInDuration, ::Const.Tactical.Settings.SkillIconStayDuration, ::Const.Tactical.Settings.SkillIconFadeOutDuration, ::Const.Tactical.Settings.SkillIconMovement);
	local sounds = [
		"sounds/combat/dlc6/status_on_fire_01.wav",
		"sounds/combat/dlc6/status_on_fire_02.wav",
		"sounds/combat/dlc6/status_on_fire_03.wav"
	];
	::Sound.play(sounds[::Math.rand(0, sounds.len() - 1)], ::Const.Sound.Volume.Actor, _entity.getPos());
	local damageMult = _entity.getCurrentProperties().DamageReceivedFireMult;
	local damage = ::Math.rand(15, 30);
	if (isFriendly)
	{
		damage = ::Math.max(1, ::Math.floor(damage * 0.5));
	}

	local hitInfo = clone ::Const.Tactical.HitInfo;
	hitInfo.DamageRegular = damage * damageMult;
	hitInfo.DamageArmor = damage;
	hitInfo.DamageDirect = 0.1;
	hitInfo.DamageType = ::Const.Damage.DamageType.Burning;
	hitInfo.BodyPart = ::Const.BodyPart.Body;
	hitInfo.BodyDamageMult = 1.0;
	hitInfo.FatalityChanceMult = 0.0;
	hitInfo.Injuries = isFriendly ? null : ::Const.Injury.Burning;
	hitInfo.InjuryThresholdMult = isFriendly ? 100.0 : 0.67;
	hitInfo.IsPlayingArmorSound = false;
	_entity.onDamageReceived(_entity, null, hitInfo);

	if ((!_entity.isAlive() || _entity.isDying()) && !_entity.isPlayerControlled() && (tileEffect == null || tileEffect.IsByPlayer))
	{
		::updateAchievement("BurnThemAll", 1, 1);
	}
};
