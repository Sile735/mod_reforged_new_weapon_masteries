// T2 Concussive Strikes (rework of Reforged's perk)
//  Core:       mace hits to the head daze the target for 1 turn. If it was already controlled they stun it instead
//              (1 turn; Knock Out, Knock Over and Strike Down are guaranteed their own stun). A controlled target that
//              cannot be stunned (immune or stunned already) is dazed.
//  One-handed: Bash / Knock Out cost 1 AP less against controlled targets (see "AP discount" in mace_helpers.nut),
//              and hits against controlled targets refund 25% of the skill's Fatigue cost.
//              "Controlled" is checked before the hit, so this hit's own daze does not count.
//  Two-handed: stunning with Strike Down / Knock Over dazes 1 random adjacent enemy (see ::NWM.Mace.onStun).
//              Killing an enemy with a 1-tile mace attack (so not with the Polemace) dazes all enemies next to it.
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

		if (_bodyPart == ::Const.BodyPart.Head && _targetEntity.isAlive())
		{
			if (wasControlled && ::NWM.Mace.canStun(_targetEntity))
			{
				// Skills with their own stun apply it themselves right after the hit (Strike Down's lasts longer)
				if ("NWM_HasOwnStun" in _skill.m)
					this.m.NWM_GuaranteedStunID = _targetEntity.getID();
				else if (::NWM.Mace.applyStun(actor, _targetEntity, ::NWM.Mace.ConcussiveStunTurns) && !::NWM.Mace.isTwoHanded(_skill))
					::NWM.Mace.guardUp(actor);
			}
			else
			{
				::NWM.Mace.applyDaze(actor, _targetEntity, ::NWM.Mace.ConcussiveDazeTurns);
			}
		}
	}}.onTargetHit;

	// Two-handed: a kill in melee range dazes every enemy next to the victim (who is still on its tile here)
	q.onTargetKilled = @(__original) { function onTargetKilled( _targetEntity, _skill )
	{
		__original(_targetEntity, _skill);

		if (!::NWM.Mace.isMaceAttack(_skill) || !::NWM.Mace.isTwoHanded(_skill) || _skill.getMaxRange() != 1)
			return;

		local actor = this.getContainer().getActor();
		if (_targetEntity.isAlliedWith(actor) || !_targetEntity.isPlacedOnMap())
			return;

		foreach (enemy in ::NWM.Mace.getDazeTargets(actor, _targetEntity.getTile()))
		{
			::NWM.Mace.applyDaze(actor, enemy, ::NWM.Mace.ConcussiveKillDazeTurns);
		}
	}}.onTargetKilled;
});
