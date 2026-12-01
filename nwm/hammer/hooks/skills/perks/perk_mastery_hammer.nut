// T4 Hammer Mastery (vanilla + Reforged: 25% less Fatigue, +33% armor damage for Destroy / Demolish Armor,
// Dented Armor on heavy armor, no Polehammer adjacency penalty - all kept)
//  Added:   Demolish Armor costs 1 AP less. Not on top of the reach mastery discount (nwm/reach_mastery.nut): on the
//           Polehammer and Halberd that one already gives the -1, so Demolish Armor costs 5 there, not 4.
//           Two-handed: Staggered inflicted by two-handed hammer attacks lasts 1 turn longer (2 -> 3). The window
//           is opened here, the turns are added in hooks/skills/effects/staggered_effect.nut.
//  Removed: Pummel for two-handed hammers and Shatter's +5% chance to hit. Both moved to Ironbreaker
//           (perk_rf_deep_impact.nut, Shatter in hooks/skills/actives/hammer_skills.nut).
::NWM.HooksMod.hook("scripts/skills/perks/perk_mastery_hammer", function(q) {
	// Reforged adds Pummel to two-handed hammers here; Ironbreaker does that now. Reforged's onAdded still calls
	// onEquip for the current weapon, which is harmless with this empty version.
	q.onEquip = @() { function onEquip( _item )
	{
	}}.onEquip;

	// Same approach as Reforged's Polearm Mastery: lower the skill's AP after the skill container's update reset it.
	// Skipped when the reach mastery discount already lowers Demolish Armor (no double dipping).
	q.onAfterUpdate = @(__original) { function onAfterUpdate( _properties )
	{
		__original(_properties);
		local demolish = this.getContainer().getSkillByID("actives.demolish_armor");
		if (demolish != null && demolish.m.ActionPointCost > 1 && !::NWM.ReachMastery.isDiscounted(demolish))
			demolish.m.ActionPointCost = ::Math.max(1, demolish.m.ActionPointCost - ::NWM.Hammer.MasteryDemolishAPDiscount);
	}}.onAfterUpdate;

	// Stagger window: open while this character uses a two-handed hammer attack (Smite, Shatter, Pummel ...).
	// The MSU events wrap the whole skill use, and only fire on the user's own skills.
	q.onBeforeAnySkillExecuted = @(__original) { function onBeforeAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		__original(_skill, _targetTile, _targetEntity, _forFree);
		if (::NWM.Hammer.isTwoHandedHammerAttack(_skill))
			::NWM.Hammer.StaggerWindowUserID = this.getContainer().getActor().getID();
	}}.onBeforeAnySkillExecuted;

	q.onAnySkillExecuted = @(__original) { function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		__original(_skill, _targetTile, _targetEntity, _forFree);
		this.NWM_closeStaggerWindow();
	}}.onAnySkillExecuted;

	// Safety net: never let a window survive the battle (e.g. if a skill use was interrupted by an error)
	q.onCombatFinished = @(__original) { function onCombatFinished()
	{
		__original();
		this.NWM_closeStaggerWindow();
	}}.onCombatFinished;

	// Closes the window only if this character opened it
	q.NWM_closeStaggerWindow <- function()
	{
		local actor = this.getContainer().getActor();
		if (actor != null && ::NWM.Hammer.StaggerWindowUserID == actor.getID())
			::NWM.Hammer.StaggerWindowUserID = null;
	}
});
