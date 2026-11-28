// Knock Out (1H maces, lute, goblin staff), Knock Over (Polemace and others), Strike Down (2H maces):
// same stun rules as vanilla (100% with Mace Mastery, otherwise 75%), hooked so that the reworked perks
// can react to a stun (::NWM.Mace.onStun: 2H shockwave, 1H Melee Defense after stunning).
::NWM.Mace.hookStunSkill("scripts/skills/actives/knock_out", 1);
::NWM.Mace.hookStunSkill("scripts/skills/actives/knock_over_skill", 1);
::NWM.Mace.hookStunSkill("scripts/skills/actives/strike_down_skill", 2);

// Bash and Knock Out are the only one-handed mace skills: they get the Concussive Strikes AP discount
// against controlled targets (::NWM.Mace.hookDiscountSkill; the discount only applies to mace attacks).
::NWM.Mace.hookDiscountSkill("scripts/skills/actives/bash");
::NWM.Mace.hookDiscountSkill("scripts/skills/actives/knock_out");
