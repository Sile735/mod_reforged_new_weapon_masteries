// T4 Mace Mastery (on top of vanilla + Reforged: 25% less Fatigue, Bear Down, no Polemace adjacency penalty)
//  Core:       Knock Out / Knock Over / Strike Down stun at 85% instead of always (see mace_helpers.nut).
//  One-handed: after stunning with a mace, +10 Melee Defense until your next turn (set in ::NWM.Mace.onStun).
//  Two-handed: two-handed mace attacks ignore an additional 15% of armor against controlled targets.
//  Reach:      Knock Over has +10% stun chance when used from 2 tiles away (see getStunChance).
::NWM.HooksMod.hook("scripts/skills/perks/perk_mastery_mace", function(q) {
	q.m.NWM_IsGuardActive <- false;

	q.onUpdate = @(__original) { function onUpdate( _properties )
	{
		__original(_properties);
		if (this.m.NWM_IsGuardActive)
			_properties.MeleeDefense += ::NWM.Mace.MasteryGuardMeleeDefense;
	}}.onUpdate;

	q.onAnySkillUsed = @(__original) { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		__original(_skill, _targetEntity, _properties);
		if (_targetEntity != null && ::NWM.Mace.isMaceAttack(_skill) && ::NWM.Mace.isTwoHanded(_skill) && ::NWM.Mace.isControlled(_targetEntity))
			_properties.DamageDirectAdd += ::NWM.Mace.MasteryArmorIgnore;
	}}.onAnySkillUsed;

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
