// T2 Concussive Strikes (rework of Reforged's perk)
//  Core:       mace hits to the head daze the target for 1 turn.
//  One-handed: hits against controlled targets refund 1 Action Point and 25% of the skill's Fatigue cost.
//              "Controlled" is checked before the hit, so this hit's own daze does not count.
//  Two-handed: stunning with Strike Down / Knock Over dazes all adjacent enemies (see ::NWM.Mace.onStun).
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_concussive_strikes", function(q) {
	q.m.NWM_TargetWasControlled <- false;	// set right before each hit

	q.onBeforeTargetHit = @(__original) { function onBeforeTargetHit( _skill, _targetEntity, _hitInfo )
	{
		__original(_skill, _targetEntity, _hitInfo);
		this.m.NWM_TargetWasControlled = _targetEntity != null && ::NWM.Mace.isControlled(_targetEntity);
	}}.onBeforeTargetHit;

	// Replaces Reforged's version (which stunned on 2H head hits and only dazed with 1H)
	q.onTargetHit = @() { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		local wasControlled = this.m.NWM_TargetWasControlled;
		this.m.NWM_TargetWasControlled = false;

		if (!::NWM.Mace.isMaceAttack(_skill) || !this.RF_isNewSkillUseOrEntity(_targetEntity))
			return;

		local actor = this.getContainer().getActor();

		// One-handed: refund on hits against controlled targets (also if the hit kills)
		if (wasControlled && !::NWM.Mace.isTwoHanded(_skill))
		{
			actor.setActionPoints(::Math.min(actor.getActionPointsMax(), actor.getActionPoints() + ::NWM.Mace.ConcussiveControlledAPRefund));
			local fatigueRefund = ::Math.round(_skill.getFatigueCost() * ::NWM.Mace.ConcussiveControlledFatigueRefund);
			actor.setFatigue(::Math.max(0, actor.getFatigue() - fatigueRefund));
			actor.setDirty(true);
		}

		if (_bodyPart == ::Const.BodyPart.Head && _targetEntity.isAlive())
			::NWM.Mace.applyDaze(actor, _targetEntity, ::NWM.Mace.ConcussiveDazeTurns);
	}}.onTargetHit;
});
