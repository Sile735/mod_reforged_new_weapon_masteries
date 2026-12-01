// The 2-tile AP discount of every reach mastery (see nwm/reach_mastery.nut).
// Polearm Mastery: replaces Reforged's version, which discounted every two-handed weapon.
::NWM.HooksMod.hook("scripts/skills/perks/perk_mastery_polearm", function(q) {
	q.onAfterUpdate = @() { function onAfterUpdate( _properties )
	{
		::NWM.ReachMastery.apply(this);
	}}.onAfterUpdate;
});

foreach (mastery in ::NWM.ReachMastery.Masteries)
{
	if (mastery.ID == "perk.mastery.polearm")
		continue;

	::NWM.HooksMod.hook(mastery.Script, function(q) {
		q.onAfterUpdate = @(__original) { function onAfterUpdate( _properties )
		{
			__original(_properties);
			::NWM.ReachMastery.apply(this);
		}}.onAfterUpdate;
	});
}
