// T4 Mace Mastery (on top of vanilla + Reforged: 25% less Fatigue, Bear Down, 100% stun with Knock Out /
// Knock Over / Strike Down, no Polemace adjacency penalty)
//  One-handed: after stunning with a mace, +10 Melee Defense until your next turn (set in ::NWM.Mace.onStun).
//              While that bonus is active the perk shows up in the status effect row (icon + mini icon above the
//              character) with an extra tooltip line, like Reforged does for some of its perks.
//  Two-handed: every two-handed mace hit dazes the target (unless immune or already dazed).
::NWM.HooksMod.hook("scripts/skills/perks/perk_mastery_mace", function(q) {
	q.m.NWM_IsGuardActive <- false;

	// Also a status effect, so the status effect row can show it (only while not hidden, see isHidden)
	q.create = @(__original) { function create()
	{
		__original();
		this.m.Type = this.m.Type | ::Const.SkillType.StatusEffect;
		this.m.IconMini = "nwm_mace_mastery_mini";	// brushes/nwm_icons.brush
	}}.create;

	// Visible only while the one-handed Melee Defense bonus is active
	q.isHidden = @(__original) { function isHidden()
	{
		return !this.m.NWM_IsGuardActive || __original();
	}}.isHidden;

	q.getTooltip = @(__original) { function getTooltip()
	{
		local ret = __original();
		if (this.m.NWM_IsGuardActive)
		{
			ret.push({
				id = 20,
				type = "text",
				icon = "ui/icons/melee_defense.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+" + ::NWM.Mace.MasteryGuardMeleeDefense) + " [Melee Defense|Concept.MeleeDefense] until your next [turn|Concept.Turn] (from stunning an enemy)")
			});
		}
		return ret;
	}}.getTooltip;

	q.onUpdate = @(__original) { function onUpdate( _properties )
	{
		__original(_properties);
		if (this.m.NWM_IsGuardActive)
			_properties.MeleeDefense += ::NWM.Mace.MasteryGuardMeleeDefense;
	}}.onUpdate;

	// Two-handed: every hit dazes the target. Dazed counts as Controlled, so from the second hit on the target
	// also triggers Bear Down, Bone Breaker's armor ignore and Executioner. A hit that stuns dazes as well
	// (both effects coexist). applyDaze skips daze-immune and already dazed targets, so it never refreshes.
	q.onTargetHit = @(__original) { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		__original(_skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor);
		if (_targetEntity.isAlive() && ::NWM.Mace.isMaceAttack(_skill) && ::NWM.Mace.isTwoHanded(_skill))
			::NWM.Mace.applyDaze(this.getContainer().getActor(), _targetEntity, ::NWM.Mace.MasteryDazeTurns);
	}}.onTargetHit;

	q.onTurnStart = @(__original) { function onTurnStart()
	{
		__original();
		this.m.NWM_IsGuardActive = false;
	}}.onTurnStart;

	q.onCombatFinished = @(__original) { function onCombatFinished()
	{
		__original();
		this.m.NWM_IsGuardActive = false;
	}}.onCombatFinished;
});
