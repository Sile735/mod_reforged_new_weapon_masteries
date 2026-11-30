// T4 Cleaver Mastery: Reforged's mastery without its extra Bleeding stack on cleaver hits (Bleeding stacks now come
// from Mauler). Reforged added the stack in onTargetHit and the matching line in onQueryTooltip; both are replaced
// with the vanilla behavior (nothing). Bloodlust, Disarm, Gouge and the Voulge are untouched.
::NWM.HooksMod.hook("scripts/skills/perks/perk_mastery_cleaver", function(q) {
	q.onTargetHit = @() { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
	}}.onTargetHit;

	q.onQueryTooltip = @() { function onQueryTooltip( _skill, _tooltip )
	{
	}}.onQueryTooltip;
});
