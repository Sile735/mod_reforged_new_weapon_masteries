// =====================================================================================================
// Axe - shared rules and numbers
// =====================================================================================================
// The Axe group stays as Reforged made it (Dismantle, Axe Mastery, Dismemberment), with one addition:
//
//  T2 Dismantle - Smash Shield (vanilla Split Shield, renamed by Reforged) used with an axe deals 25% more damage to
//                 shields and 25% more Fatigue to the target (hooks/skills/actives/split_shield.nut).
// =====================================================================================================

::NWM.Axe <- {
	DismantleSmashShieldMult = 1.25,	// T2: Smash Shield damage to shields and Fatigue, with an axe

	// An axe, including hybrids (Axehammer)
	function isAxe( _item )
	{
		return !::MSU.isNull(_item) && _item.isItemType(::Const.Items.ItemType.Weapon) && _item.isWeaponType(::Const.Items.WeaponType.Axe);
	}

	// The weapon whose Shield Damage Smash Shield uses (Reforged reads the main hand for the shield damage and the
	// skill's own item for the Fatigue; both are the same weapon in practice)
	function getSmashShieldWeapon( _skill )
	{
		local weapon = _skill.getItem();
		return ::MSU.isNull(weapon) ? _skill.getContainer().getActor().getMainhandItem() : weapon;
	}

	// Whether Dismantle boosts this Smash Shield
	function isDismantleBoosted( _skill )
	{
		if (_skill.getContainer() == null || !_skill.getContainer().hasSkill("perk.rf_dismantle"))
			return false;
		return this.isAxe(this.getSmashShieldWeapon(_skill));
	}
};
