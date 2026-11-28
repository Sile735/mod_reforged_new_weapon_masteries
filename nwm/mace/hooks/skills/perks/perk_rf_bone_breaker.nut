// T7 Bone Breaker (rework of Reforged's perk)
//  Core:       every mace hit adds a stack of Crushed (-5 Melee Defense, -5 Initiative, whole battle),
//              also against stun-immune enemies.
//  One-handed: up to 5 Crushed stacks, and every hit also adds a stack of Winded (-3 Fatigue Recovery, up to 5).
//  Two-handed: up to 3 Crushed stacks. Hits on controlled targets always inflict an injury (Reforged's
//              mechanic, now 2H only). When a hit injures a stun-immune enemy, it inflicts one additional injury.
//              Both injury effects: at most once per target per turn each.
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_bone_breaker", function(q) {
	q.m.NWM_InjuriesBeforeHit <- -1;	// temporary injuries of the target right before the hit
	q.m.NWM_ExtraInjuryTargets <- null;	// IDs that already got the extra injury this turn; created per instance

	q.create = @(__original) { function create()
	{
		__original();
		this.m.NWM_ExtraInjuryTargets = [];
	}}.create;

	// Crushed / Winded on every hit
	q.onTargetHit = @(__original) { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		__original(_skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor);
		// No RF_isNewSkillUseOrEntity here: onTargetHit runs once per hit anyway, and that check is reserved for the
		// injuries in onAnySkillExecuted (calling it twice per use would block them)
		if (!_targetEntity.isAlive() || !::NWM.Mace.isMaceAttack(_skill))
			return;

		if (::NWM.Mace.isTwoHanded(_skill))
		{
			::NWM.Mace.addStacks(_targetEntity, "scripts/skills/effects/nwm_crushed_effect", "effects.nwm_crushed", 1, ::NWM.Mace.CrushedMaxStacks2H);
		}
		else
		{
			::NWM.Mace.addStacks(_targetEntity, "scripts/skills/effects/nwm_crushed_effect", "effects.nwm_crushed", 1, ::NWM.Mace.CrushedMaxStacks1H);
			::NWM.Mace.addStacks(_targetEntity, "scripts/skills/effects/nwm_winded_effect", "effects.nwm_winded", 1, ::NWM.Mace.WindedMaxStacks);
		}
	}}.onTargetHit;

	// Remember the target's injuries before the hit, to know afterwards whether the hit injured it
	q.onBeforeTargetHit = @(__original) { function onBeforeTargetHit( _skill, _targetEntity, _hitInfo )
	{
		__original(_skill, _targetEntity, _hitInfo);	// Reforged stores _hitInfo in m.__HitInfo
		this.m.NWM_InjuriesBeforeHit = _targetEntity != null ? ::NWM.Mace.countInjuries(_targetEntity) : -1;
	}}.onBeforeTargetHit;

	// Two-handed injuries (replaces Reforged's 1H 50% / 2H 100% version, keeps its injury mechanism)
	q.onAnySkillExecuted = @() { function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		local hitInfo = this.m.__HitInfo;
		local injuriesBefore = this.m.NWM_InjuriesBeforeHit;
		this.m.__HitInfo = null;
		this.m.NWM_InjuriesBeforeHit = -1;

		if (hitInfo == null || _targetEntity == null || !_targetEntity.isAlive() || !_targetEntity.getCurrentProperties().IsAffectedByInjuries)
			return;
		if (!::NWM.Mace.isMaceAttack(_skill) || !::NWM.Mace.isTwoHanded(_skill) || !this.RF_isNewSkillUseOrEntity(_targetEntity))
			return;

		local id = _targetEntity.getID();

		// Guaranteed injury against controlled targets (once per target per turn)
		if (::NWM.Mace.isControlled(_targetEntity) && this.m.__TargetsThisTurn.find(id) == null)
		{
			this.m.__TargetsThisTurn.push(id);
			this.nwm_applyInjury(_skill, _targetEntity, hitInfo);
		}

		// Additional injury when this hit injured a stun-immune enemy (once per target per turn).
		// Counts injuries from the damage itself and from the guaranteed injury above.
		if (_targetEntity.isAlive() && _targetEntity.getCurrentProperties().IsImmuneToStun && injuriesBefore >= 0
			&& ::NWM.Mace.countInjuries(_targetEntity) > injuriesBefore && this.m.NWM_ExtraInjuryTargets.find(id) == null)
		{
			this.m.NWM_ExtraInjuryTargets.push(id);
			this.nwm_applyInjury(_skill, _targetEntity, hitInfo);
		}
	}}.onAnySkillExecuted;

	// Inflicts an injury regardless of the damage threshold (Reforged's Bone Breaker mechanism)
	q.nwm_applyInjury <- function( _skill, _target, _hitInfo )
	{
		local injuryHitInfo = clone _hitInfo;
		injuryHitInfo.InjuryThresholdMult = 0.0001;
		_target.MV_applyInjury(_skill, injuryHitInfo);
	}

	q.onTurnStart = @(__original) { function onTurnStart()
	{
		__original();
		this.m.NWM_ExtraInjuryTargets.clear();
	}}.onTurnStart;

	q.onCombatFinished = @(__original) { function onCombatFinished()
	{
		__original();
		this.m.NWM_ExtraInjuryTargets.clear();
		this.m.NWM_InjuriesBeforeHit = -1;
	}}.onCombatFinished;
});
