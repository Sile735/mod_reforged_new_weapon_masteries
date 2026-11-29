// Smash Shield (vanilla Split Shield, renamed by Reforged) - T2 Dismantle: with an axe, 25% more damage to shields and
// 25% more Fatigue to the target.
//
// Both numbers come from the weapon's Shield Damage (Reforged: getShieldDamage() for the shield, RF_getFatigueDamage()
// for the Fatigue), which ignores damage properties. So, like Ironbreaker's halving for hammers
// (nwm/hammer/hooks/skills/actives/hammer_skills.nut), the weapon's ShieldDamage is raised for the duration of the use,
// and also while the tooltip is built so it shows the boosted numbers. Rounded down.
// When both apply (an Axehammer with Dismantle and a ready Ironbreaker discount), they multiply.
::NWM.HooksMod.hook("scripts/skills/actives/split_shield", function(q) {
	// Boosts the weapon's ShieldDamage if Dismantle applies. Returns what NWM_restoreDismantle needs, or null.
	q.NWM_applyDismantle <- function()
	{
		if (!::NWM.Axe.isDismantleBoosted(this))
			return null;

		local weapon = ::NWM.Axe.getSmashShieldWeapon(this);
		local saved = { Weapon = weapon, ShieldDamage = weapon.m.ShieldDamage };
		weapon.m.ShieldDamage = ::Math.floor(weapon.m.ShieldDamage * ::NWM.Axe.DismantleSmashShieldMult);
		return saved;
	}

	q.NWM_restoreDismantle <- function( _saved )
	{
		if (_saved != null)
			_saved.Weapon.m.ShieldDamage = _saved.ShieldDamage;
	}

	q.onUse = @(__original) { function onUse( _user, _targetTile )
	{
		local saved = this.NWM_applyDismantle();
		local ret = __original(_user, _targetTile);
		this.NWM_restoreDismantle(saved);
		return ret;
	}}.onUse;

	q.getTooltip = @(__original) { function getTooltip()
	{
		local saved = this.NWM_applyDismantle();
		local ret = __original();
		this.NWM_restoreDismantle(saved);
		return ret;
	}}.getTooltip;
});
