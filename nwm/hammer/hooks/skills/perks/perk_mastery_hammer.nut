// T4 Hammer Mastery (vanilla + Reforged: 25% less Fatigue, +33% armor damage for Destroy / Demolish Armor,
// Dented Armor on heavy armor, no Polehammer adjacency penalty - all kept)
//  Added:   Demolish Armor costs 1 AP less (Polehammer and Halberd: 6 -> 5, with Polearm Mastery 4).
//  Removed: Pummel for two-handed hammers and Shatter's +5% chance to hit. Both moved to Ironbreaker
//           (perk_rf_deep_impact.nut, Shatter in hooks/skills/actives/hammer_skills.nut).
::NWM.HooksMod.hook("scripts/skills/perks/perk_mastery_hammer", function(q) {
	// Reforged adds Pummel to two-handed hammers here; Ironbreaker does that now. Reforged's onAdded still calls
	// onEquip for the current weapon, which is harmless with this empty version.
	q.onEquip = @() { function onEquip( _item )
	{
	}}.onEquip;

	// Same approach as Reforged's Polearm Mastery: lower the skill's AP after the skill container's update reset it.
	// Both subtract from the current cost, so the two masteries stack.
	q.onAfterUpdate = @(__original) { function onAfterUpdate( _properties )
	{
		__original(_properties);
		local demolish = this.getContainer().getSkillByID("actives.demolish_armor");
		if (demolish != null && demolish.m.ActionPointCost > 1)
			demolish.m.ActionPointCost = ::Math.max(1, demolish.m.ActionPointCost - ::NWM.Hammer.MasteryDemolishAPDiscount);
	}}.onAfterUpdate;
});
