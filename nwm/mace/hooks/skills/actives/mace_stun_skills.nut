// Knock Out (1H maces, lute, goblin staff), Knock Over (Polemace and others), Strike Down (2H maces):
// same stun rules as vanilla (100% with Mace Mastery, otherwise 75%), hooked so that the reworked perks
// can react to a stun (::NWM.Mace.onStun: 2H shockwave, 1H Melee Defense after stunning).
::NWM.Mace.hookStunSkill("scripts/skills/actives/knock_out", 1);
::NWM.Mace.hookStunSkill("scripts/skills/actives/knock_over_skill", 1);
::NWM.Mace.hookStunSkill("scripts/skills/actives/strike_down_skill", 2);

// Bash and Knock Out are the only one-handed mace skills: they get the Concussive Strikes AP discount
// against controlled targets (target-dependent cost, nwm/cost_target.nut; only applies to mace attacks).
::NWM.CostTarget.addAPModifier(function( _skill, _target, _cost )
{
	if (_cost <= 0 || !::NWM.Mace.isDiscountTarget(_skill, _target))
		return _cost;
	return ::Math.max(0, _cost - ::NWM.Mace.ConcussiveControlledAPDiscount);
});
::NWM.CostTarget.hookSkill("scripts/skills/actives/bash");
::NWM.CostTarget.hookSkill("scripts/skills/actives/knock_out");
