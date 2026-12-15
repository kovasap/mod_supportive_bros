// =========================================================================================
// Supportive Bros - Multi-Use Poison Items (3 Uses, N/3 Display)
// =========================================================================================
// Uses item.m.Condition / m.ConditionMax (3.0 / 3.0) so remaining uses serialize cleanly
// with vanilla save files without changing save format.
// =========================================================================================

local poisonItemPaths = [
	"scripts/items/accessory/poison_item",
	"scripts/items/accessory/spider_poison_item"
];

foreach (path in poisonItemPaths)
{
	::SupportiveBros.HooksMod.hook(path, function(q) {
		q.m.SB_UsesManaged <- true;

		q.create = @(__original) function()
		{
			__original();
			this.m.Condition = 3.0;
			this.m.ConditionMax = 3.0;
		}

		q.isAmountShown = @() function()
		{
			return true;
		}

		q.getAmountString = @() function()
		{
			return "" + ::Math.floor(this.m.Condition) + "/" + ::Math.floor(this.m.ConditionMax);
		}

		q.getAmountColor = @() function()
		{
			return this.m.Condition <= 1.0 ? ::Const.UI.Color.NegativeValue : "#ffffff";
		}

		q.isToBeRepaired = @() function()
		{
			return false;
		}

		q.setToBeRepaired = @() function( _r )
		{
			return false;
		}

		q.getValue = @() function()
		{
			if (this.m.ConditionMax <= 0) return this.m.Value;
			return ::Math.floor(this.m.Value * (this.m.Condition / this.m.ConditionMax));
		}

		q.getTooltip = @(__original) function()
		{
			local ret = __original();
			local usesText = "Has [color=" + ::Const.UI.Color.PositiveValue + "]" + ::Math.floor(this.m.Condition) + "/" + ::Math.floor(this.m.ConditionMax) + "[/color] uses remaining before being consumed";
			local replaced = false;

			foreach (entry in ret)
			{
				if ("text" in entry && typeof entry.text == "string" && entry.text.find("destroyed on use") != null)
				{
					entry.text = usesText;
					replaced = true;
					break;
				}
			}

			if (!replaced)
			{
				ret.push({
					id = 65,
					type = "text",
					icon = "ui/icons/special.png",
					text = usesText
				});
			}

			return ret;
		}

		q.onDeserialize = @(__original) function( _in )
		{
			__original(_in);
			if (this.m.Condition <= 0.0)
			{
				this.m.Condition = 1.0;
			}
			else if (this.m.Condition > this.m.ConditionMax)
			{
				this.m.Condition = this.m.ConditionMax;
			}
		}

		q.SB_consumeUse <- function()
		{
			this.m.Condition = ::Math.max(0.0, this.m.Condition - 1.0);
			if (this.m.Condition <= 0.0)
			{
				this.removeSelf();
			}
		}
	});
}
