// Staggered (vanilla): -50% Initiative, pushed back in the turn order, lasts 2 turns (counted down at the end of
// each of the target's turns). Two-handed hammers inflict it with Smite (always), Shatter (33%) and Pummel.
//
// T4 Hammer Mastery, two-handed rider: Staggered inflicted by a two-handed hammer attack lasts
// ::NWM.Hammer.MasteryStaggerExtraTurns turn(s) longer.
//
// The skills create and add the effect themselves, after their attack, so the effect can't see who inflicted it.
// Hammer Mastery opens a "stagger window" for the duration of a qualifying skill use (perk_mastery_hammer.nut);
// every Staggered added or refreshed on someone other than the attacker inside that window gets the extra turns.
// All three skills add the effect synchronously inside their use, so the window covers them.
::NWM.HooksMod.hook("scripts/skills/effects/staggered_effect", function(q) {
	// Adds the extra turns if this Staggered comes from a qualifying two-handed hammer attack
	q.NWM_applyMasteryExtraTurns <- function()
	{
		local userID = ::NWM.Hammer.StaggerWindowUserID;
		if (userID == null || this.isGarbage())		// no window open, or the target shook it off (removed in onAdded)
			return;

		// Not the attacker himself: Reforged's Return Favor staggers an attacker who misses, during his own attack
		if (this.getContainer().getActor().getID() == userID)
			return;

		this.m.TurnsLeft += ::NWM.Hammer.MasteryStaggerExtraTurns;
	}

	q.onAdded = @(__original) { function onAdded()
	{
		__original();
		this.NWM_applyMasteryExtraTurns();
	}}.onAdded;

	// Staggering an already staggered target resets the duration (to 2 turns), so the bonus is added again
	q.onRefresh = @(__original) { function onRefresh()
	{
		__original();
		this.NWM_applyMasteryExtraTurns();
	}}.onRefresh;

	// Combat log ("has staggered X for two turns"). Vanilla only knows one and two turns.
	q.getEffectDurationString = @(__original) { function getEffectDurationString()
	{
		switch (this.m.TurnsLeft)
		{
			case 3: return "three turns";
			case 4: return "four turns";
		}
		return this.m.TurnsLeft > 4 ? this.m.TurnsLeft + " turns" : __original();
	}}.getEffectDurationString;
});
