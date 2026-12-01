// T4 Dagger Mastery
// Unchanged from Reforged: skills build up 25% less Fatigue; Stab, Puncture, Deathblow and the Estoc's Stab,
// Perforate and Skewer cost 1 AP less
// (vanilla IsSpecializedInDaggers, handled by the skills themselves). Swift Stab only gets the Fatigue part.
//
// Changed: dagger attacks ALWAYS ignore all of the target's Reach Advantage. Reforged only allowed it on your own
// turn against targets acting after you this round; now it works on every dagger attack you make, attacks of
// opportunity included. It does not change the enemy's Reach when they attack you.
::NWM.HooksMod.hook("scripts/skills/perks/perk_mastery_dagger", function(q) {
	// Replaces Reforged's version (which also checked the target's turn and the active entity)
	q.onAnySkillUsed = @() { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (!_skill.isAttack() || _skill.isRanged() || !::NWM.Dagger.isDagger(_skill.getItem()))
			return;
		_properties.OffensiveReachIgnore += 999;	// as Reforged: effectively ignores any Reach Advantage
	}}.onAnySkillUsed;
});
