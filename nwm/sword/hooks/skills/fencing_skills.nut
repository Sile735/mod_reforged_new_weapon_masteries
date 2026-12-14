// Fencing swords carry what Fencer's first line used to give (see nwm/sword/sword_helpers.nut):
// Sword Thrust and Lunge +10% chance to hit (player characters only, like Reforged's own modifier),
// Sword Thrust, Lunge and Riposte 20% less Fatigue when the skill comes from a fencing sword.
local S = ::NWM.Sword;

foreach (script in ["scripts/skills/actives/rf_sword_thrust_skill", "scripts/skills/actives/lunge_skill"])
{
	::NWM.HooksMod.hook(script, function(q) {
		q.create = @(__original) { function create()
		{
			__original();
			this.m.MeleeSkillAdd = ::NWM.Sword.FencingHitChance;	// Reforged applies it to player characters only
		}}.create;
	});
}

foreach (script in ["scripts/skills/actives/rf_sword_thrust_skill", "scripts/skills/actives/lunge_skill", "scripts/skills/actives/riposte"])
{
	::NWM.HooksMod.hook(script, function(q) {
		q.onAfterUpdate = @(__original) { function onAfterUpdate( _properties )
		{
			__original(_properties);
			if (::NWM.Sword.isFencingWeapon(this.getItem()))
				this.m.FatigueCostMult *= ::NWM.Sword.FencingFatigueMult;
		}}.onAfterUpdate;
	});
}
