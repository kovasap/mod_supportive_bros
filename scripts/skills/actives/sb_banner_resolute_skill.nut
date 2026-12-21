this.sb_banner_resolute_skill <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "actives.sb_banner_resolute";
		this.m.Name = "Banner Posture: Resolute";
		this.m.Description = "Hold the company banner high in a resolute posture, inspiring nearby brothers with bonus Resolve until you switch to another posture.";
		this.m.Icon = "skills/sb_banner_resolute.png";
		this.m.IconDisabled = "skills/sb_banner_resolute_sw.png";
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
				icon = "ui/icons/bravery.png",
				text = ::Reforged.Mod.Tooltips.parseString("Switch the banner to [color=" + ::Const.UI.Color.PositiveValue + "]Resolute[/color] posture (stays active until you switch to another posture)")
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Grants nearby brothers within " + ::MSU.Text.colorPositive("4") + " tiles the standard banner [$ $|Concept.Bravery] bonus")
			}
		]);

		local item = this.getItem();
		if (item != null && !item.isNull() && item.SB_getPosture() == ::SupportiveBros.BannerPosture.Resolute)
		{
			ret.push({
				id = 20,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Banner is already in Resolute posture")
			});
		}

		return ret;
	}

	function isUsable()
	{
		local item = this.getItem();
		if (item == null || item.isNull()) return false;
		if (item.SB_getPosture() == ::SupportiveBros.BannerPosture.Resolute) return false;
		return this.skill.isUsable();
	}

	function onUse( _user, _targetTile )
	{
		local item = this.getItem();
		if (item != null && !item.isNull())
		{
			item.SB_setPosture(::SupportiveBros.BannerPosture.Resolute);
		}

		if (!_user.isHiddenToPlayer())
		{
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " shifts the banner into Resolute posture");
		}
		return true;
	}
});
