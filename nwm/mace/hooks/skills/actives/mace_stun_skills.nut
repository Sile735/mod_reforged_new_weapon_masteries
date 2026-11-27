// Knock Out (1H maces, lute, goblin staff), Knock Over (Polemace and others), Strike Down (2H maces):
// stun chance comes from ::NWM.Mace.getStunChance (85% with Mace Mastery instead of guaranteed).
::NWM.Mace.hookStunSkill("scripts/skills/actives/knock_out", 1);
::NWM.Mace.hookStunSkill("scripts/skills/actives/knock_over_skill", 1);
::NWM.Mace.hookStunSkill("scripts/skills/actives/strike_down_skill", 2);
