this.sb_banner_aggressive_skill <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "actives.sb_banner_aggressive";
		this.m.Name = "Banner Posture: Aggressive";
		this.m.Description = "Dip the company banner forward into an aggressive posture, spurring nearby brothers to surge in morale whenever they strike the enemy until you switch to another posture.";
		this.m.Icon = "skills/sb_banner_aggressive.png";
		this.m.IconDisabled = "skills/sb_banner_aggressive_sw.png";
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
				text = ::Reforged.Mod.Tooltips.parseString("Switch the banner to [color=" + ::Const.UI.Color.PositiveValue + "]Aggressive[/color] posture (stays active until you switch to another posture, replacing Resolute's [$ $|Concept.Bravery] bonus)")
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Brothers within " + ::MSU.Text.colorPositive("4") + " tiles roll " + ::MSU.Text.colorPositive("2") + " positive [Morale Checks|Concept.MoraleCheck] whenever hitting an enemy; if both pass, they go up a morale state")
			}
		]);

		local item = this.getItem();
		if (item != null && !item.isNull() && item.SB_getPosture() == ::SupportiveBros.BannerPosture.Aggressive)
		{
			ret.push({
				id = 20,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Banner is already in Aggressive posture")
			});
		}

		return ret;
	}

	function isUsable()
	{
		local item = this.getItem();
		if (item == null || item.isNull()) return false;
		if (item.SB_getPosture() == ::SupportiveBros.BannerPosture.Aggressive) return false;
		return this.skill.isUsable();
	}

	function onUse( _user, _targetTile )
	{
		local item = this.getItem();
		if (item != null && !item.isNull())
		{
			item.SB_setPosture(::SupportiveBros.BannerPosture.Aggressive);
		}

		if (!_user.isHiddenToPlayer())
		{
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " shifts the banner into Aggressive posture");
		}
		return true;
	}
});
