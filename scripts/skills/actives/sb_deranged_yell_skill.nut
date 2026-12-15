this.sb_deranged_yell_skill <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "actives.sb_deranged_yell";
		this.m.Name = "Deranged Yell";
		this.m.Description = "Let loose a bone-chilling, unhinged shriek in a short, wide cone, forcing every enemy caught in it to pass a morale check.";
		this.m.Icon = "skills/sb_deranged_yell.png";
		this.m.IconDisabled = "skills/sb_deranged_yell_sw.png";
		this.m.Overlay = "active_41";
		this.m.SoundOnUse = [
			"sounds/enemies/warcry_01.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.UtilityTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = true;
		this.m.IsTargetingActor = false;
		this.m.IsAOE = true;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.ActionPointCost = 7;
		this.m.FatigueCost = 30;
		this.m.MinRange = 1;
		this.m.MaxRange = 1;
		this.m.MaxLevelDifference = 2;
	}

	function getTooltip()
	{
		local ret = this.skill.getDefaultUtilityTooltip();

		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/morale.png",
			text = ::Reforged.Mod.Tooltips.parseString("Trigger a negative [Morale Check|Concept.MoraleCheck] on all enemies in a short, wide cone (2 adjacent tiles and the 3 tiles directly behind them)")
		});

		return ret;
	}

	function getAffectedTiles( _targetTile )
	{
		local ret = [];
		local seen = {};
		local ownTile = this.m.Container.getActor().getTile();
		local maxLevelDiff = this.m.MaxLevelDifference;
		local dir = ownTile.getDirectionTo(_targetTile);
		local nextDir = dir - 1 >= 0 ? dir - 1 : ::Const.Direction.COUNT - 1;

		local function addTile( _t )
		{
			if (_t == null) return;
			if (::Math.abs(_t.Level - ownTile.Level) > maxLevelDiff) return;
			local key = _t.ID;
			if (!(key in seen))
			{
				seen[key] <- true;
				ret.push(_t);
			}
		}

		// Row 1: 2 adjacent targets (target tile + CCW adjacent tile)
		local t1 = _targetTile;
		local t2 = ownTile.hasNextTile(nextDir) ? ownTile.getNextTile(nextDir) : null;
		addTile(t1);
		addTile(t2);

		// Row 2: 3 tiles forming the wider second row behind the 2 adjacent tiles
		if (t1 != null)
		{
			if (t1.hasNextTile(dir)) addTile(t1.getNextTile(dir));
			if (t1.hasNextTile(nextDir)) addTile(t1.getNextTile(nextDir));
		}
		if (t2 != null)
		{
			if (t2.hasNextTile(nextDir)) addTile(t2.getNextTile(nextDir));
		}

		return ret;
	}

	function onTargetSelected( _targetTile )
	{
		foreach (t in this.getAffectedTiles(_targetTile))
		{
			::Tactical.getHighlighter().addOverlayIcon(::Const.Tactical.Settings.AreaOfEffectIcon, t, t.Pos.X, t.Pos.Y);
		}
	}

	function onUse( _user, _targetTile )
	{
		local affectedTiles = this.getAffectedTiles(_targetTile);

		foreach (tile in affectedTiles)
		{
			if (!tile.IsOccupiedByActor) continue;
			local target = tile.getEntity();
			if (target == null || !target.isAlive() || target.isDying()) continue;
			if (target.isAlliedWith(_user)) continue;
			if (target.getMoraleState() == ::Const.MoraleState.Ignore || target.getMoraleState() == ::Const.MoraleState.Fleeing) continue;

			target.checkMorale(-1, 0, ::Const.MoraleCheckType.MentalAttack);
		}

		if (!_user.isHiddenToPlayer())
		{
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " lets out a deranged yell!");
		}

		return true;
	}
});
