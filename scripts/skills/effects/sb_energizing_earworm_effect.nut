this.sb_energizing_earworm_effect <- ::inherit("scripts/skills/skill", {
	m = {
		FatigueReduction = 10
	},
	function create()
	{
		this.m.ID = "effects.sb_energizing_earworm";
		this.m.Name = "Energizing Earworm";
		this.m.Description = "An infectious, upbeat lute melody sticks in this character's head, lightening the strain of their next ability.";
		this.m.Icon = "skills/sb_energizing_earworm.png";
		this.m.IconMini = "hd_inspired_by_song_effect_mini";
		this.m.Overlay = "status_effect_56";
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.Order = ::Const.SkillOrder.VeryLast;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function getTooltip()
	{
		return [
			{
				id = 1,
				type = "title",
				text = this.getName()
			},
			{
				id = 2,
				type = "description",
				text = this.getDescription()
			},
			{
				id = 10,
				type = "text",
				icon = "ui/icons/fatigue.png",
				text = ::Reforged.Mod.Tooltips.parseString("Your next ability costs " + ::MSU.Text.colorPositive("-" + this.m.FatigueReduction) + " [Fatigue|Concept.Fatigue]")
			}
		];
	}

	function onAfterUpdate( _properties )
	{
		foreach (activeSkill in this.getContainer().getActor().getSkills().getAllSkillsOfType(::Const.SkillType.Active))
		{
			if (activeSkill.m.FatigueCost > 0)
			{
				activeSkill.m.FatigueCost = ::Math.max(0, activeSkill.m.FatigueCost - this.m.FatigueReduction);
			}
		}
	}

	function onAnySkillExecutedFully( _skill, _targetTile, _targetEntity, _forFree )
	{
		if (!_forFree && _skill != null && _skill.isType(::Const.SkillType.Active))
		{
			this.removeSelf();
		}
	}
});
