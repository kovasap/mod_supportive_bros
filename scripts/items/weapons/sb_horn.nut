this.sb_horn <- ::inherit("scripts/items/weapons/weapon", {
	m = {},
	function create()
	{
		this.weapon.create();
		this.m.ID = "weapon.sb_horn";
		this.m.Name = "War Horn";
		this.m.Description = "A hollowed-out beast horn banded with bronze. Its deep blast cuts through the din of battle to direct nearby brothers.";
		this.m.Categories = "Musical Instrument, One-Handed";
		this.m.IconLarge = "weapons/melee/sb_horn.png";
		this.m.Icon = "weapons/melee/sb_horn_70x70.png";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.BlockedSlotType = null;
		this.m.ItemType = ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.MeleeWeapon | ::Const.Items.ItemType.OneHanded;
		this.m.IsDoubleGrippable = false;
		this.m.AddGenericSkill = true;
		this.m.ShowQuiver = false;
		this.m.ShowArmamentIcon = true;
		this.m.ArmamentIcon = "icon_sb_horn";
		this.m.Value = 350;
		this.m.Condition = 6.0;
		this.m.ConditionMax = 6.0;
		this.m.StaminaModifier = -2;
		this.m.RegularDamage = 5;
		this.m.RegularDamageMax = 10;
		this.m.ArmorDamageMult = 0.2;
		this.m.DirectDamageMult = 0.4;
		this.m.Reach = 1;
		this.m.IsDroppedAsLoot = true;
	}

	function onEquip()
	{
		this.weapon.onEquip();
		this.addSkill(::new("scripts/skills/actives/sb_horn_hold_steady_skill"));
		this.addSkill(::new("scripts/skills/actives/sb_horn_onslaught_skill"));
	}
});
