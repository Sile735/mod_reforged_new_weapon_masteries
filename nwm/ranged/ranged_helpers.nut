// =====================================================================================================
// Ranged - Hybridization moves to the Ranged Combat group
// =====================================================================================================
// Reforged: Hybridization is tier 3 of the Throwing group and only works with throwing weapons.
// Now: tier 1 of the Ranged Combat group (pg.rf_ranged), working with every ranged weapon.
//  - 10% of base Ranged Skill as Melee Skill and Melee Defense (unchanged).
//  - Throwing attacks: +20% of current Melee Skill as chance to hit (unchanged).
//  - Bow, crossbow and firearm attacks: half of that (+10%), only against targets up to 4 tiles away.
//  - Once per turn, swapping to or from any ranged weapon is free (Reforged: throwing weapons only).
// =====================================================================================================

::NWM.Ranged <- {
	HybridThrowingMult = 0.2,		// throwing: chance to hit = this x current Melee Skill
	HybridShooterMult = 0.1,		// bows / crossbows / firearms: half of the throwing value
	HybridShooterMaxDistance = 4,	// bows / crossbows / firearms: only up to this many tiles

	function getRangedWeapon( _skill )
	{
		if (_skill == null || !_skill.isRanged() || !_skill.isAttack())
			return null;
		local weapon = _skill.getItem();
		if (::MSU.isNull(weapon) || !weapon.isItemType(::Const.Items.ItemType.Weapon))
			return null;
		return weapon;
	}

	function isThrowing( _skill )
	{
		local weapon = this.getRangedWeapon(_skill);
		return weapon != null && weapon.isWeaponType(::Const.Items.WeaponType.Throwing);
	}

	function isShooter( _skill )
	{
		local weapon = this.getRangedWeapon(_skill);
		return weapon != null && !weapon.isWeaponType(::Const.Items.WeaponType.Throwing) && (weapon.isWeaponType(::Const.Items.WeaponType.Bow) || weapon.isWeaponType(::Const.Items.WeaponType.Crossbow) || weapon.isWeaponType(::Const.Items.WeaponType.Firearm));
	}
};
