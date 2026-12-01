// Hybridization works with every ranged weapon (see nwm/ranged/ranged_helpers.nut)
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_hybridization", function(q) {
	q.getTooltip = @() { function getTooltip()
	{
		local ret = this.skill.getTooltip();
		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/special.png",
			text = "Can switch to or from a ranged weapon for free"
		});
		ret.push({
			id = 11,
			type = "text",
			icon = "ui/icons/warning.png",
			text = "Will expire upon switching any item"
		});
		return ret;
	}}.getTooltip;

	q.onAnySkillUsed = @() { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (_targetEntity == null)
			return;

		if (::NWM.Ranged.isThrowing(_skill))
		{
			_properties.RangedSkill += this.getRangedBonus();
		}
		else if (::NWM.Ranged.isShooter(_skill))
		{
			if (_targetEntity.getTile().getDistanceTo(this.getContainer().getActor().getTile()) <= ::NWM.Ranged.HybridShooterMaxDistance)
				_properties.RangedSkill += this.NWM_getShooterBonus();
		}
	}}.onAnySkillUsed;

	q.getItemActionCost = @() { function getItemActionCost( _items )
	{
		if (this.m.IsSpent)
			return null;

		foreach (item in _items)
		{
			if (item != null && item.isItemType(::Const.Items.ItemType.Weapon) && item.isItemType(::Const.Items.ItemType.RangedWeapon))
				return 0;
		}
	}}.getItemActionCost;

	q.onQueryTooltip = @() { function onQueryTooltip( _skill, _tooltip )
	{
		local text = null;
		if (::NWM.Ranged.isThrowing(_skill))
		{
			local bonus = this.getRangedBonus();
			if (bonus != 0)
				text = format("Has %s chance to hit due to [%s|Perk+%s]", ::MSU.Text.colorizeValue(bonus, {AddSign = true, AddPercent = true}), this.m.Name, this.ClassName);
		}
		else if (::NWM.Ranged.isShooter(_skill))
		{
			local bonus = this.NWM_getShooterBonus();
			if (bonus != 0)
				text = format("Has %s chance to hit against targets up to %s tiles away due to [%s|Perk+%s]", ::MSU.Text.colorizeValue(bonus, {AddSign = true, AddPercent = true}), "" + ::NWM.Ranged.HybridShooterMaxDistance, this.m.Name, this.ClassName);
		}

		if (text != null)
		{
			_tooltip.push({
				id = 15,
				type = "text",
				icon = "ui/icons/hitchance.png",
				text = ::Reforged.Mod.Tooltips.parseString(text)
			});
		}
	}}.onQueryTooltip;

	q.getRangedBonus = @() { function getRangedBonus()
	{
		return ::Math.floor(this.getContainer().getActor().getCurrentProperties().getMeleeSkill() * ::NWM.Ranged.HybridThrowingMult);
	}}.getRangedBonus;

	q.NWM_getShooterBonus <- function()
	{
		return ::Math.floor(this.getContainer().getActor().getCurrentProperties().getMeleeSkill() * ::NWM.Ranged.HybridShooterMult);
	}

	q.isSkillValid = @() { function isSkillValid( _skill )
	{
		return ::NWM.Ranged.isThrowing(_skill) || ::NWM.Ranged.isShooter(_skill);
	}}.isSkillValid;
});
