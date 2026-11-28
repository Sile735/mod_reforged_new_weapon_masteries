// Rattled (Reforged, applied by Rattle): -3 Reach until the end of the target's turn.
// Reworked: stacks up to ::NWM.Hammer.RattledMaxStacks times (-3 Reach per stack). Reforged's Rattle applies it
// once per target per attack, so a one-handed hammer reaches 2 stacks with two attacks in a turn.
// Applying it again refreshes it (vanilla skill_container.add calls onRefresh on the existing, non-stacking
// effect) - that is where the stack is added. It still disappears at the end of the target's turn.
::NWM.HooksMod.hook("scripts/skills/effects/rf_rattled_effect", function(q) {
	q.m.NWM_Stacks <- 1;

	q.onRefresh = @(__original) { function onRefresh()
	{
		__original();
		this.m.NWM_Stacks = ::Math.min(::NWM.Hammer.RattledMaxStacks, this.m.NWM_Stacks + 1);
	}}.onRefresh;

	q.getName = @(__original) { function getName()
	{
		return __original() + " (" + this.m.NWM_Stacks + "/" + ::NWM.Hammer.RattledMaxStacks + ")";
	}}.getName;

	// Replaces Reforged's Reach line with the total for the current stacks
	q.getTooltip = @() { function getTooltip()
	{
		local ret = this.skill.getTooltip();
		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/rf_reach.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.m.ReachModifier * this.m.NWM_Stacks, {AddSign = true}) + " [Reach|Concept.Reach]")
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Stacks up to " + ::NWM.Hammer.RattledMaxStacks + " times. Removed at the end of this character\'s [turn|Concept.Turn]")
			}
		]);
		return ret;
	}}.getTooltip;

	q.onUpdate = @() { function onUpdate( _properties )
	{
		_properties.Reach += this.m.ReachModifier * this.m.NWM_Stacks;
	}}.onUpdate;
});
