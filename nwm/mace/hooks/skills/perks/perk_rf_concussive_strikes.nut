// T2 Concussive Strikes (rework of Reforged's perk)
//  Core:       mace hits to the head of a controlled target always stun it (1 turn; Knock Out, Knock Over and Strike
//              Down are guaranteed their own stun).
//  One-handed: Bash / Knock Out cost 1 AP less against controlled targets (see "AP discount" in mace_helpers.nut),
//              and hits against controlled targets refund 25% of the skill's Fatigue cost.
//              "Controlled" is checked before the hit, so effects of this hit itself (Mace Mastery's daze) do not count.
//  Two-handed: stunning with Strike Down / Knock Over sends a shockwave: the enemy next to the target that is closest
//              to the user is dazed, the others next to it must pass a Resolve check or be dazed (::NWM.Mace.shockwave).
//              Killing an adjacent enemy does the same (Polemace included, but not from 2 tiles away).
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_concussive_strikes", function(q) {
	q.m.NWM_TargetWasControlled <- false;	// set right before each hit
	q.m.NWM_GuaranteedStunID <- null;		// target whose stun by the skill in use is guaranteed (::NWM.Mace.hookStunSkill)

	q.onBeforeTargetHit = @(__original) { function onBeforeTargetHit( _skill, _targetEntity, _hitInfo )
	{
		__original(_skill, _targetEntity, _hitInfo);
		this.m.NWM_TargetWasControlled = _targetEntity != null && ::NWM.isControlled(_targetEntity);
	}}.onBeforeTargetHit;

	// Replaces Reforged's version (which stunned on 2H head hits and only dazed with 1H)
	q.onTargetHit = @() { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		local wasControlled = this.m.NWM_TargetWasControlled;
		this.m.NWM_TargetWasControlled = false;

		if (!::NWM.Mace.isMaceAttack(_skill) || !this.RF_isNewSkillUseOrEntity(_targetEntity))
			return;

		local actor = this.getContainer().getActor();

		// One-handed: Fatigue refund on hits against controlled targets (also if the hit kills)
		if (wasControlled && !::NWM.Mace.isTwoHanded(_skill))
		{
			local fatigueRefund = ::Math.round(_skill.getFatigueCost() * ::NWM.Mace.ConcussiveControlledFatigueRefund);
			actor.setFatigue(::Math.max(0, actor.getFatigue() - fatigueRefund));
			actor.setDirty(true);
		}

		if (wasControlled && _bodyPart == ::Const.BodyPart.Head && ::NWM.Mace.canStun(_targetEntity))
		{
			// Skills with their own stun apply it themselves right after the hit (Strike Down's lasts longer)
			if ("NWM_HasOwnStun" in _skill.m)
				this.m.NWM_GuaranteedStunID = _targetEntity.getID();
			else if (::NWM.Mace.applyStun(actor, _targetEntity, ::NWM.Mace.ConcussiveStunTurns) && !::NWM.Mace.isTwoHanded(_skill))
				::NWM.Mace.guardUp(actor);
		}
	}}.onTargetHit;

	// Two-handed: killing an adjacent enemy sends the same shockwave (the victim is still on its tile here)
	q.onTargetKilled = @(__original) { function onTargetKilled( _targetEntity, _skill )
	{
		__original(_targetEntity, _skill);

		if (!::NWM.Mace.isMaceAttack(_skill) || !::NWM.Mace.isTwoHanded(_skill))
			return;

		local actor = this.getContainer().getActor();
		if (_targetEntity.isAlliedWith(actor) || !_targetEntity.isPlacedOnMap() || !actor.isPlacedOnMap())
			return;

		if (actor.getTile().getDistanceTo(_targetEntity.getTile()) == 1)
			::NWM.Mace.shockwave(actor, _targetEntity.getTile());
	}}.onTargetKilled;
});
