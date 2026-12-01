// =====================================================================================================
// Throwing - Heavy Hand (new T3 perk of the Throwing group) and its Heavy Throw skill
// =====================================================================================================
//  T3 Heavy Hand (new) - throwing attacks deal +1% damage per 5 points of Melee Skill.
//                        Gives Heavy Throw to javelins and throwing axes. Not to throwing spears (no ammo, the spear
//                        is thrown away and always hits a shield), slings or spiked balls.
//                        Player-only: no enemy gets the Throwing group.
//  Heavy Throw (new)   - the weapon's own throw (same accuracy, range, ammo, armor penetration) for 6 AP and 25
//                        Fatigue, with +20% armor penetration on top, and on a hit a chance to knock the target
//                        back 1 tile: 2x the thrower's Melee Skill minus the target's Ranged Defense (almost always).
//  Hybridization moved to the Ranged Combat group (nwm/ranged); Heavy Hand takes its tier.
// =====================================================================================================

::NWM.Throwing <- {
	// ---- Numbers (all tunable here)
	HeavyHandMeleeSkillPerPct = 5,		// +1% throwing damage per this many points of Melee Skill
	HeavyThrowAP = 6,
	HeavyThrowFatigue = 25,
	HeavyThrowDirectDamageAdd = 0.2,	// +20% armor penetration on top of the weapon's own
	HeavyThrowKnockbackMeleeMult = 2,	// knockback chance = this x Melee Skill - target's Ranged Defense

	// Heavy Throw is added to every throwing weapon (the weapon's own skills may not exist yet when it is equipped)
	// and copies the weapon's javelin or axe throw. Without one (throwing spears, slings, spiked balls) it stays hidden.
	function isThrowingWeapon( _item )
	{
		return !::MSU.isNull(_item) && _item.isItemType(::Const.Items.ItemType.Weapon) && _item.isWeaponType(::Const.Items.WeaponType.Throwing);
	}

	// The weapon's own throw that Heavy Throw copies, or null
	function getBaseThrow( _item )
	{
		if (!this.isThrowingWeapon(_item))
			return null;
		foreach (skill in _item.getSkills())
		{
			switch (skill.getID())
			{
				case "actives.throw_javelin":
				case "actives.throw_axe":
					return skill;
			}
		}
		return null;
	}

	// A ranged attack made with a throwing weapon
	function isThrowingAttack( _skill )
	{
		if (_skill == null || !_skill.isAttack() || !_skill.isRanged())
			return false;
		local weapon = _skill.getItem();
		return !::MSU.isNull(weapon) && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Throwing);
	}

	// Heavy Hand's damage bonus in percent, e.g. 14 for 70 Melee Skill
	function getHeavyHandPct( _actor )
	{
		return ::Math.floor(_actor.getCurrentProperties().getMeleeSkill() / this.HeavyHandMeleeSkillPerPct);
	}

	// Heavy Throw's knockback chance against _target (0-100)
	function getKnockbackChance( _actor, _target )
	{
		local chance = this.HeavyThrowKnockbackMeleeMult * _actor.getCurrentProperties().getMeleeSkill() - _target.getCurrentProperties().getRangedDefense();
		return ::Math.max(0, ::Math.min(100, chance));
	}
};
