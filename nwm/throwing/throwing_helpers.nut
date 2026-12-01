// =====================================================================================================
// Throwing - Heavy Hand (new T3 perk of the Throwing group) and its Heavy Throw skill
// =====================================================================================================
//  T3 Heavy Hand (new) - throwing attacks deal +1% damage per 5 points of Melee Skill.
//                        Gives Heavy Throw to every throwing weapon except slings: javelins, throwing axes, bolas
//                        (spiked balls) and throwing spears (no ammo: thrown away after use, and Heavy Throw aims at the
//                        target even behind a shield, unlike the spear's own throw).
//                        Player-only: no enemy gets the Throwing group.
//  Heavy Throw (new)   - the weapon's own throw (same accuracy, range, ammo, armor penetration) for 6 AP and 25
//                        Fatigue, with +20% armor penetration on top, and on a hit a chance to knock the target
//                        back 1 tile: 2x the thrower's Melee Skill minus the target's Ranged Defense (almost always),
//                        then a second roll for 1 more tile at 1x Melee Skill minus Ranged Defense.
//  Hybridization moved to the Ranged Combat group (nwm/ranged); Heavy Hand takes its tier.
// =====================================================================================================

::NWM.Throwing <- {
	// ---- Numbers (all tunable here)
	HeavyHandMeleeSkillPerPct = 5,		// +1% throwing damage per this many points of Melee Skill
	HeavyThrowAP = 6,
	HeavyThrowFatigue = 25,
	HeavyThrowDirectDamageAdd = 0.2,	// +20% armor penetration on top of the weapon's own
	HeavyThrowKnockbackMeleeMult = 2,	// knockback chance = this x Melee Skill - target's Ranged Defense
	HeavyThrowSecondKnockbackMeleeMult = 1,	// after a knockback, chance of 1 more tile = this x Melee Skill - Ranged Defense
	// HIDDEN on purpose (not in any tooltip or the README): a target knocked back the full 2 tiles takes this share of
	// the throw's damage (Hitpoints + armor) again when it lands, ignoring armor
	HeavyThrowSlamDamagePct = 0.2,
	// HIDDEN on purpose (no tooltip): brothers with the Strong trait get this much extra chance on each knockback roll,
	// and this much more Heavy Throw damage
	StrongTraitID = "trait.strong",
	StrongKnockbackBonus = 25,
	StrongDamageMult = 1.05,

	// Heavy Throw is added to every throwing weapon (the weapon's own skills may not exist yet when it is equipped)
	// and copies the weapon's own throw. Without one (slings) it stays hidden.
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
				case "actives.throw_balls":
				case "actives.throw_spear":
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

	function isStrong( _actor )
	{
		return _actor.getSkills().hasSkill(this.StrongTraitID);
	}

	// Heavy Throw's knockback chance against _target (0-100): _meleeMult x Melee Skill - the target's Ranged Defense
	function getKnockbackChance( _actor, _target, _meleeMult )
	{
		local chance = _meleeMult * _actor.getCurrentProperties().getMeleeSkill() - _target.getCurrentProperties().getRangedDefense();
		if (this.isStrong(_actor))
			chance += this.StrongKnockbackBonus;	// hidden
		return ::Math.max(0, ::Math.min(100, chance));
	}
};
