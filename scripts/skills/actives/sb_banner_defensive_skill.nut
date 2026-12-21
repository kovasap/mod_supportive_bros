this.sb_banner_defensive_skill <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "actives.sb_banner_defensive";
		this.m.Name = "Banner Posture: Defensive";
		this.m.Description = "Plant the company banner into a defensive posture, bolstering the morale of nearby brothers whenever enemy attacks fail to strike them until you switch to another posture.";
		this.m.Icon = "skills/sb_banner_defensive.png";
		this.m.IconDisabled = "skills/sb_banner_defensive_sw.png";
		this.m.Overlay = "perk_42_active";
		this.m.SoundOnUse = [
			"sounds/combat/rally_the_troops_01.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.NonTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = false;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsIgnoredAsAOO = true;
		this.m.ActionPointCost = 3;
		this.m.FatigueCost = 10;
	}

	function getTooltip()
	{
		local ret = this.skill.getDefaultUtilityTooltip();

		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/morale.png",
				text = ::Reforged.Mod.Tooltips.parseString("Switch the banner to [color=" + ::Const.UI.Color.PositiveValue + "]Defensive[/color] posture (stays active until you switch to another posture, replacing Resolute's [$ $|Concept.Bravery] bonus)")
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Brothers within " + ::MSU.Text.colorPositive("4") + " tiles roll " + ::MSU.Text.colorPositive("2") + " positive [Morale Checks|Concept.MoraleCheck] whenever being missed by an attack; if both pass, they go up a morale state")
			}
		]);

		local item = this.getItem();
		if (item != null && !item.isNull() && item.SB_getPosture() == ::SupportiveBros.BannerPosture.Defensive)
		{
			ret.push({
				id = 20,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Banner is already in Defensive posture")
			});
		}

		return ret;
	}

	function isUsable()
	{
		local item = this.getItem();
		if (item == null || item.isNull()) return false;
		if (item.SB_getPosture() == ::SupportiveBros.BannerPosture.Defensive) return false;
		return this.skill.isUsable();
	}

	function onUse( _user, _targetTile )
	{
		local item = this.getItem();
		if (item != null && !item.isNull())
		{
			item.SB_setPosture(::SupportiveBros.BannerPosture.Defensive);
		}

		if (!_user.isHiddenToPlayer())
		{
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " shifts the banner into Defensive posture");
		}
		return true;
	}
});
