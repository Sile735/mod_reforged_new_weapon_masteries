// T7 Bone Breaker (rework of Reforged's perk)
//  Core:       every mace hit adds a stack of Crushed (-5 Melee Defense, -5 Initiative, whole battle),
//              also against stun-immune enemies.
//  One-handed: up to 5 Crushed stacks, and every hit also adds a stack of Winded (-3 Fatigue Recovery, up to 5).
//  Two-handed: up to 3 Crushed stacks. Hits on controlled targets always inflict an injury (Reforged's
//              mechanic, now 2H only); +20% damage against stun-immune targets.
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_bone_breaker", function(q) {
	// Crushed / Winded on every hit
	q.onTargetHit = @(__original) { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		__original(_skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor);
		// No RF_isNewSkillUseOrEntity here: onTargetHit runs once per hit anyway, and that check is reserved for the
		// injury in onAnySkillExecuted (calling it twice per use would block the injury)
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

	// Two-handed: +20% damage against stun-immune targets
	q.onAnySkillUsed = @(__original) { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		__original(_skill, _targetEntity, _properties);
		if (_targetEntity != null && ::NWM.Mace.isMaceAttack(_skill) && ::NWM.Mace.isTwoHanded(_skill) && _targetEntity.getCurrentProperties().IsImmuneToStun)
			_properties.DamageTotalMult *= ::NWM.Mace.BoneBreakerStunImmuneDamageMult;
	}}.onAnySkillUsed;

	// Two-handed: guaranteed injury against controlled targets (replaces Reforged's 1H 50% / 2H 100% version,
	// keeps its once-per-target-per-turn limit and its injury mechanism)
	q.onAnySkillExecuted = @() { function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		local hitInfo = this.m.__HitInfo;
		this.m.__HitInfo = null;

		if (hitInfo == null || _targetEntity == null || !_targetEntity.isAlive() || !_targetEntity.getCurrentProperties().IsAffectedByInjuries)
			return;
		if (!::NWM.Mace.isMaceAttack(_skill) || !::NWM.Mace.isTwoHanded(_skill) || !::NWM.Mace.isControlled(_targetEntity))
			return;
		if (this.m.__TargetsThisTurn.find(_targetEntity.getID()) != null || !this.RF_isNewSkillUseOrEntity(_targetEntity))
			return;

		this.m.__TargetsThisTurn.push(_targetEntity.getID());
		local injuryHitInfo = clone hitInfo;
		injuryHitInfo.InjuryThresholdMult = 0.0001;
		_targetEntity.MV_applyInjury(_skill, injuryHitInfo);
	}}.onAnySkillExecuted;
});
