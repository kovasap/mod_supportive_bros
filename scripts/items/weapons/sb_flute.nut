this.sb_flute <- ::inherit("scripts/items/weapons/weapon", {
	m = {},
	function create()
	{
		this.weapon.create();
		this.m.ID = "weapon.sb_flute";
		this.m.Name = "Flute";
		this.m.Description = "A carved wooden flute whose clear, lilting melody steadies breath and spurs a tired brother back into the fray.";
		this.m.Categories = "Musical Instrument, Two-Handed";
		this.m.IconLarge = "weapons/melee/sb_flute.png";
		this.m.Icon = "weapons/melee/sb_flute_70x70.png";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.BlockedSlotType = ::Const.ItemSlot.Offhand;
		this.m.ItemType = ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.MeleeWeapon | ::Const.Items.ItemType.TwoHanded;
		this.m.IsDoubleGrippable = false;
		this.m.AddGenericSkill = true;
		this.m.ShowQuiver = false;
		this.m.ShowArmamentIcon = true;
		this.m.ArmamentIcon = "icon_sb_flute";
		this.m.Value = 280;
		this.m.Condition = 6.0;
		this.m.ConditionMax = 6.0;
		this.m.StaminaModifier = -2;
		this.m.RegularDamage = 5;
		this.m.RegularDamageMax = 10;
		this.m.ArmorDamageMult = 0.2;
		this.m.DirectDamageMult = 0.4;
		this.m.Reach = 2;
		this.m.IsDroppedAsLoot = true;
	}

	function onEquip()
	{
		this.weapon.onEquip();
		this.addSkill(::new("scripts/skills/actives/sb_reinvigorate_skill"));
		this.addSkill(::new("scripts/skills/actives/sb_distracting_dirge_skill"));
	}
});
