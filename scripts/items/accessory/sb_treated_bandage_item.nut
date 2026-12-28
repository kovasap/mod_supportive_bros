// =========================================================================================
// Supportive Bros - Medicinally Treated Bandages (Refillable Bag Accessory)
// =========================================================================================
// Crafted from Spider Silk and Poison Glands. Restores 15 HP, cures Bleeding, Poison, and
// Acid effects, and treats fresh temporary injuries. One use per battle; refills after
// battle using 4 Medical Supplies.
// =========================================================================================

this.sb_treated_bandage_item <- ::inherit("scripts/items/accessory/accessory", {
	m = {
		SB_Refillable = true,
		SB_RefillMedicine = 4,
		SB_RefillTools = 0,
		SB_RefillAmmo = 0,
		SB_SuppressConsume = false
	},

	function create()
	{
		this.accessory.create();
		this.m.ID = "accessory.sb_treated_bandage";
		this.m.Name = "Medicinally Treated Bandages";
		this.m.Description = "Fine spider-silk bandages steeped in soothing herbal salves. Applying them restores 15 Hitpoints, treats fresh injuries, and cures Bleeding and Acid effects.";
		this.m.SlotType = ::Const.ItemSlot.Bag;
		this.m.IsAllowedInBag = true;
		this.m.IsDroppedAsLoot = false;
		this.m.ShowOnCharacter = false;
		this.m.IconLarge = "";
		this.m.Icon = "consumables/sb_treated_bandages.png";
		this.m.StaminaModifier = -2;
		this.m.Value = 400;
		this.m.Condition = 1.0;
		this.m.ConditionMax = 1.0;
	}

	function isAmountShown()
	{
		return true;
	}

	function getAmountString()
	{
		return this.m.Condition >= 1.0 ? "1/1" : "0/1";
	}

	function getAmountColor()
	{
		return this.m.Condition >= 1.0 ? "#ffffff" : ::Const.UI.Color.NegativeValue;
	}

	function isToBeRepaired()
	{
		return false;
	}

	function setToBeRepaired( _r )
	{
		return false;
	}

	function getValue()
	{
		return this.m.Condition >= 1.0 ? this.m.Value : ::Math.floor(this.m.Value * 0.8);
	}

	function getTooltip()
	{
		local result = this.accessory.getTooltip();
		local costStr = ::SupportiveBros.formatRefillCostString(this.m.SB_RefillMedicine, this.m.SB_RefillTools, this.m.SB_RefillAmmo);

		result.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/health.png",
				text = "Restores [color=" + ::Const.UI.Color.PositiveValue + "]15[/color] Hitpoints when applied"
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Cures Bleeding and Acid effects and treats fresh temporary injuries"
			},
			{
				id = 65,
				type = "text",
				icon = "ui/icons/special.png",
				text = "One use per battle. Refills after battle using " + costStr
			}
		]);

		if (this.m.Condition < 1.0)
		{
			result.push({
				id = 68,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Empty — requires ") + costStr + ::MSU.Text.colorNegative(" to refill")
			});
		}

		return result;
	}

	function playInventorySound( _eventType )
	{
		::Sound.play("sounds/cloth_01.wav", ::Const.Sound.Volume.Inventory);
	}

	function onEquip()
	{
		this.accessory.onEquip();
		local skill = ::new("scripts/skills/actives/sb_treated_bandage_skill");
		skill.setItem(this);
		this.addSkill(skill);
	}

	function onPutIntoBag()
	{
		this.onEquip();
	}

	function onDeserialize( _in )
	{
		this.accessory.onDeserialize(_in);
		this.m.Condition = (this.m.Condition >= 1.0) ? 1.0 : 0.0;
	}

	function SB_consumeUse()
	{
		this.m.Condition = 0.0;
	}
});
