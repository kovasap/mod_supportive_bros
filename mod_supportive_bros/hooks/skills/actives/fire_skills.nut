// =========================================================================================
// Supportive Bros - Fire Skills Hook (Master of Fire: Triple Duration)
// =========================================================================================
// Triples fire tile duration (and stamps SB_MasterOfFire for higher injury chance) for
// Fire Pots (thrown and slung) and Flaming Arrows when used by a Master of Fire.
// =========================================================================================

::SupportiveBros.HooksMod.hook("scripts/skills/actives/throw_fire_bomb_skill", function(q) {
	q.getTooltip = @(__original) function()
	{
		local ret = __original();
		local actor = this.getContainer().getActor();
		if (actor != null && actor.getSkills().hasSkill("perk.sb_master_of_fire"))
		{
			foreach (entry in ret)
			{
				if ("text" in entry && typeof entry.text == "string" && entry.text.find("for 2 rounds") != null)
				{
					local idx = entry.text.find("for 2 rounds");
					entry.text = entry.text.slice(0, idx) + "for [color=" + ::Const.UI.Color.PositiveValue + "]6[/color] rounds" + entry.text.slice(idx + 12);
				}
			}
		}
		return ret;
	}

	q.onApply = @(__original) function( _data )
	{
		local isMaster = _data != null && ("User" in _data) && _data.User != null && !_data.User.isNull()
			&& _data.User.getSkills().hasSkill("perk.sb_master_of_fire");

		if (!isMaster)
		{
			return __original(_data);
		}

		local currentRound = ::Time.getRound();
		local userFaction = _data.User.getFaction();
		::SupportiveBros.Temp.MasterOfFireActive = true;
		::SupportiveBros.Temp.MasterOfFireFaction = userFaction;
		__original(_data);
		::SupportiveBros.Temp.MasterOfFireActive = false;
		::SupportiveBros.Temp.MasterOfFireFaction = null;

		// Triple duration of every fire tile created/refreshed in the 7-tile blast
		local tiles = [ _data.TargetTile ];
		for (local i = 0; i < 6; i++)
		{
			if (_data.TargetTile.hasNextTile(i))
			{
				tiles.push(_data.TargetTile.getNextTile(i));
			}
		}

		foreach (tile in tiles)
		{
			if (tile.Properties.Effect != null && tile.Properties.Effect.Type == "fire")
			{
				local baseDur = ::Math.max(2, tile.Properties.Effect.Timeout - currentRound);
				local targetTimeout = currentRound + baseDur * 3;
				if (tile.Properties.Effect.Timeout < targetTimeout)
				{
					tile.Properties.Effect.Timeout = targetTimeout;
				}
				tile.Properties.Effect.SB_MasterOfFire <- true;
				tile.Properties.Effect.SB_MasterOfFireFaction <- userFaction;
			}
		}
	}
});

::SupportiveBros.HooksMod.hook("scripts/skills/actives/rf_flaming_arrows_skill", function(q) {
	q.onApply = @(__original) function( _data )
	{
		local isMaster = _data != null && ("User" in _data) && _data.User != null && !_data.User.isNull()
			&& _data.User.getSkills().hasSkill("perk.sb_master_of_fire");

		if (!isMaster)
		{
			return __original(_data);
		}

		local currentRound = ::Time.getRound();
		local userFaction = _data.User.getFaction();
		local targetTile = _data.TargetTile;
		::SupportiveBros.Temp.MasterOfFireActive = true;
		::SupportiveBros.Temp.MasterOfFireFaction = userFaction;
		__original(_data);
		::SupportiveBros.Temp.MasterOfFireActive = false;
		::SupportiveBros.Temp.MasterOfFireFaction = null;

		if (targetTile != null && targetTile.Properties.Effect != null && targetTile.Properties.Effect.Type == "fire")
		{
			local baseDur = ::Math.max(2, targetTile.Properties.Effect.Timeout - currentRound);
			local targetTimeout = currentRound + baseDur * 3;
			if (targetTile.Properties.Effect.Timeout < targetTimeout)
			{
				targetTile.Properties.Effect.Timeout = targetTimeout;
			}
			targetTile.Properties.Effect.SB_MasterOfFire <- true;
			targetTile.Properties.Effect.SB_MasterOfFireFaction <- userFaction;
		}
	}
});
