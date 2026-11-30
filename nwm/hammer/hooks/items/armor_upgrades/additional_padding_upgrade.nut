// Additional Fur Padding stops Ironbreaker's break damage on the body armor it is attached to
// (::NWM.Hammer.hasBreakPadding, ::NWM.Hammer.PaddingUpgradeIDs). This adds the matching line to its tooltips:
// getTooltip for the attachment itself (stash, shop), onArmorTooltip for the armor it is attached to.
::NWM.HooksMod.hook("scripts/items/armor_upgrades/additional_padding_upgrade", function(q) {
	q.m.NWM_BreakTooltipText <- "Absorbs the blow when [Ironbreaker|Perk+perk_rf_deep_impact] shatters this armor";

	q.getTooltip = @(__original) { function getTooltip()
	{
		local ret = __original();
		ret.push({
			id = 16,
			type = "text",
			icon = "ui/icons/direct_damage.png",
			text = ::Reforged.Mod.Tooltips.parseString(this.m.NWM_BreakTooltipText)
		});
		return ret;
	}}.getTooltip;

	q.onArmorTooltip = @(__original) { function onArmorTooltip( _result )
	{
		__original(_result);
		_result.push({
			id = 16,
			type = "text",
			icon = "ui/icons/direct_damage.png",
			text = ::Reforged.Mod.Tooltips.parseString(this.m.NWM_BreakTooltipText)
		});
	}}.onArmorTooltip;
});
