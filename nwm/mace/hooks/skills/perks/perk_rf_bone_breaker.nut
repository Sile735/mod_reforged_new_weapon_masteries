// T7 Bone Breaker (rework of Reforged's perk)
//  Core:       every mace hit adds a stack of Crushed (-5 Melee Skill, -5 Initiative, whole battle),
//              also against stun-immune enemies.
//  One-handed: up to 5 Crushed stacks, and every hit also adds a stack of Winded (-3 Fatigue Recovery, up to 5).
//  Two-handed: up to 3 Crushed stacks (a hit to the head applies all 3 at once), and attacks on controlled targets
//              ignore an additional 15% of armor.
//  Reforged's injury mechanic (guaranteed injury vs stunned/netted/... targets) is removed.
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_bone_breaker", function(q) {
	// Crushed / Winded on every hit
	q.onTargetHit = @(__original) { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		__original(_skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor);
		if (!_targetEntity.isAlive() || !::NWM.Mace.isMaceAttack(_skill))
			return;

		if (::NWM.Mace.isTwoHanded(_skill))
		{
			// A hit to the head fills Crushed up to the two-handed maximum at once
			local stacks = _bodyPart == ::Const.BodyPart.Head ? ::NWM.Mace.CrushedMaxStacks2H : 1;
			::NWM.Mace.addStacks(_targetEntity, "scripts/skills/effects/nwm_crushed_effect", "effects.nwm_crushed", stacks, ::NWM.Mace.CrushedMaxStacks2H);
		}
		else
		{
			::NWM.Mace.addStacks(_targetEntity, "scripts/skills/effects/nwm_crushed_effect", "effects.nwm_crushed", 1, ::NWM.Mace.CrushedMaxStacks1H);
			::NWM.Mace.addStacks(_targetEntity, "scripts/skills/effects/nwm_winded_effect", "effects.nwm_winded", 1, ::NWM.Mace.WindedMaxStacks);
		}
	}}.onTargetHit;

	// Two-handed: additional armor ignore against controlled targets
	q.onAnySkillUsed = @(__original) { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		__original(_skill, _targetEntity, _properties);
		if (_targetEntity != null && ::NWM.Mace.isMaceAttack(_skill) && ::NWM.Mace.isTwoHanded(_skill) && ::NWM.isControlled(_targetEntity))
			_properties.DamageDirectAdd += ::NWM.Mace.BoneBreakerArmorIgnore;
	}}.onAnySkillUsed;

	// Replaces Reforged's version, which inflicted the injury. Reforged's onBeforeTargetHit still stores the hit
	// info in m.__HitInfo; it is cleared here so no stale reference is kept between attacks.
	q.onAnySkillExecuted = @() { function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		this.m.__HitInfo = null;
	}}.onAnySkillExecuted;
});
