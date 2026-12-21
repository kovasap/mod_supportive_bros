this.perk_sb_shields_up <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.sb_shields_up";
		this.m.Name = ::Const.Strings.PerkName.SB_ShieldsUp;
		this.m.Description = ::Const.Strings.PerkDescription.SB_ShieldsUp;
		this.m.Icon = "ui/perks/perk_sb_shields_up.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}

	function onAdded()
	{
		local shield = this.getContainer().getActor().getOffhandItem();
		if (shield != null)
		{
			this.onEquip(shield);
		}
	}

	function onEquip( _item )
	{
		this.skill.onEquip(_item);
		if (_item != null && _item.isItemType(::Const.Items.ItemType.Shield))
		{
			foreach (s in _item.m.SkillPtrs)
			{
				if (s.getID() == "actives.sb_shields_up")
				{
					return;
				}
			}
			_item.addSkill(::new("scripts/skills/actives/sb_shields_up_skill"));
		}
	}

	function onRemoved()
	{
		local shield = this.getContainer().getActor().getOffhandItem();
		if (shield != null && shield.isItemType(::Const.Items.ItemType.Shield))
		{
			foreach (s in shield.m.SkillPtrs)
			{
				if (s.getID() == "actives.sb_shields_up")
				{
					shield.removeSkill(s);
					break;
				}
			}
		}
	}
});
