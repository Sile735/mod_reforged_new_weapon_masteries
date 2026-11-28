// Bear Down (Reforged, granted by Mace Mastery): +15% chance to hit the head and 33% lower injury threshold against
// targets under certain effects. Reforged keeps its own list of those effects (m.ValidEffects).
// Reworked: Bear Down uses the shared Controlled list (nwm/controlled.nut), so it works against exactly the same
// targets as the other perks that mention Controlled - Disarmed and Distracted included. Reforged's code reads
// m.ValidEffects everywhere (attack bonus and hit-chance tooltip), so replacing the list is all that is needed.
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_bear_down", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.ValidEffects = ::NWM.ControlEffects;	// shared array: one list for every Controlled check
	}}.create;
});
