this.perk_sb_blood_sacrifice <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.sb_blood_sacrifice";
		this.m.Name = ::Const.Strings.PerkName.SB_BloodSacrifice;
		this.m.Description = ::Const.Strings.PerkDescription.SB_BloodSacrifice;
		this.m.Icon = "ui/perks/perk_sb_blood_sacrifice.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsHidden = false;
	}

	function onAdded()
	{
		local weapon = this.getContainer().getActor().getMainhandItem();
		if (weapon != null)
		{
			this.onEquip(weapon);
		}
	}

	function onEquip( _item )
	{
		if (_item != null && _item.isItemType(::Const.Items.ItemType.Weapon) && _item.isWeaponType(::Const.Items.WeaponType.Dagger))
		{
			foreach (s in _item.m.SkillPtrs)
			{
				if (s.getID() == "actives.sb_share_blood")
				{
					return;
				}
			}
			_item.addSkill(::new("scripts/skills/actives/sb_share_blood_skill"));
		}
	}

	function onRemoved()
	{
		local weapon = this.getContainer().getActor().getMainhandItem();
		if (weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Dagger))
		{
			foreach (s in weapon.m.SkillPtrs)
			{
				if (s.getID() == "actives.sb_share_blood")
				{
					weapon.removeSkill(s);
					break;
				}
			}
		}
	}
});
