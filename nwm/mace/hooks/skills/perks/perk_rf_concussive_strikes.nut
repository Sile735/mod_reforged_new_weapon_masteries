// T2 Concussive Strikes (rework of Reforged's perk)
//  Core:       mace hits to the head daze the target for 1 turn.
//  One-handed: after your mace hit leaves a target Dazed or Staggered, your next Knock Out against it
//              refunds 1 Action Point and has +15% stun chance ("primed").
//  Two-handed: stunning with Strike Down / Knock Over dazes all adjacent enemies (see ::NWM.Mace.onStun).
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_concussive_strikes", function(q) {
	q.m.NWM_PrimedTargets <- null;	// target ID -> true; created per instance in create()

	q.create = @(__original) { function create()
	{
		__original();
		this.m.NWM_PrimedTargets = {};
	}}.create;

	// Replaces Reforged's version (which stunned on 2H head hits and only dazed with 1H)
	q.onTargetHit = @() { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		if (!_targetEntity.isAlive() || !::NWM.Mace.isMaceAttack(_skill) || !this.RF_isNewSkillUseOrEntity(_targetEntity))
			return;

		local actor = this.getContainer().getActor();
		if (_bodyPart == ::Const.BodyPart.Head)
			::NWM.Mace.applyDaze(actor, _targetEntity, ::NWM.Mace.ConcussiveDazeTurns);

		// One-handed: prime the next Knock Out against a dazed or staggered target
		if (!::NWM.Mace.isTwoHanded(_skill) && (_targetEntity.getSkills().hasSkill("effects.dazed") || _targetEntity.getSkills().hasSkill("effects.staggered")))
			this.m.NWM_PrimedTargets[_targetEntity.getID()] <- true;
	}}.onTargetHit;

	q.nwm_isPrimed <- function( _target )
	{
		return _target != null && (_target.getID() in this.m.NWM_PrimedTargets);
	}

	q.nwm_consumePrimed <- function( _target )
	{
		if (_target != null && (_target.getID() in this.m.NWM_PrimedTargets))
			delete this.m.NWM_PrimedTargets[_target.getID()];
	}

	q.onCombatFinished = @(__original) { function onCombatFinished()
	{
		__original();
		this.m.NWM_PrimedTargets = {};
	}}.onCombatFinished;
});
