// =====================================================================================================
// Reach masteries - the 2-tile AP discount, split per weapon class
// =====================================================================================================
// Reforged's Polearm Mastery lowers every 2-tile skill costing 6 AP to 5 on ANY two-handed melee weapon.
// Here each mastery does it for its own weapon class only: Polearm Mastery for polearms, Hammer Mastery for the
// Polehammer, Mace Mastery for the Polemace, and so on.
// No double dipping: a weapon of several classes (e.g. the Halberd: Polearm / Axe / Hammer) gets the discount once,
// from the first matching mastery in the list below, however many of them the character has.
// Flail and Sword Mastery are not in the list: the poleflails' 2-tile skills already cost 5 AP, and the 2-tile sword
// weapons (Swordstaff) are spears too.
// =====================================================================================================

::NWM.ReachMastery <- {
	APDiscount = 1,
	MinBaseAPCost = 6,	// only skills with at least this base AP cost (Reforged: > 5)

	// Mastery perk ID -> the weapon class it discounts; the first matching one the character has applies
	Masteries = [
		{ ID = "perk.mastery.polearm", Script = "scripts/skills/perks/perk_mastery_polearm", WeaponType = ::Const.Items.WeaponType.Polearm },
		{ ID = "perk.mastery.axe", Script = "scripts/skills/perks/perk_mastery_axe", WeaponType = ::Const.Items.WeaponType.Axe },
		{ ID = "perk.mastery.cleaver", Script = "scripts/skills/perks/perk_mastery_cleaver", WeaponType = ::Const.Items.WeaponType.Cleaver },
		{ ID = "perk.mastery.hammer", Script = "scripts/skills/perks/perk_mastery_hammer", WeaponType = ::Const.Items.WeaponType.Hammer },
		{ ID = "perk.mastery.mace", Script = "scripts/skills/perks/perk_mastery_mace", WeaponType = ::Const.Items.WeaponType.Mace },
		{ ID = "perk.mastery.spear", Script = "scripts/skills/perks/perk_mastery_spear", WeaponType = ::Const.Items.WeaponType.Spear }
	],

	// Tooltip tail appended to each mastery's "no longer has a penalty for attacking targets directly adjacent"
	// line. _its: "its" for a single weapon, "their" for several.
	function getTooltipTail( _its )
	{
		return ", and " + _its + " skills that cost " + this.MinBaseAPCost + " [Action Points|Concept.ActionPoints] cost " + ::MSU.Text.colorPositive(this.MinBaseAPCost - this.APDiscount) + " instead.";
	}

	// The weapon's skill qualifies (2 tiles, base cost of 6+) and the character has a mastery for the weapon's class.
	// Used by Hammer Mastery so Demolish Armor does not get its own -1 AP on top (no double dipping).
	function isDiscounted( _skill )
	{
		local container = _skill.getContainer();
		local weapon = container.getActor().getMainhandItem();
		local item = _skill.getItem();
		if (weapon == null || ::MSU.isNull(item) || item.getInstanceID() != weapon.getInstanceID() || !weapon.isItemType(::Const.Items.ItemType.TwoHanded) || !weapon.isItemType(::Const.Items.ItemType.MeleeWeapon))
			return false;
		if (_skill.getMaxRange() != 2 || _skill.getBaseValue("ActionPointCost") < this.MinBaseAPCost)
			return false;

		foreach (m in this.Masteries)
		{
			if (weapon.isWeaponType(m.WeaponType) && container.hasSkill(m.ID))
				return true;
		}
		return false;
	}

	// Called from every listed mastery's onAfterUpdate (after the skill container reset the AP costs)
	function apply( _perk )
	{
		local container = _perk.getContainer();
		local weapon = container.getActor().getMainhandItem();
		if (weapon == null || !weapon.isItemType(::Const.Items.ItemType.TwoHanded) || !weapon.isItemType(::Const.Items.ItemType.MeleeWeapon))
			return;

		foreach (m in this.Masteries)
		{
			if (!weapon.isWeaponType(m.WeaponType) || !container.hasSkill(m.ID))
				continue;

			// The first matching mastery does the work; any other one stops here
			if (m.ID != _perk.getID())
				return;

			foreach (skill in weapon.getSkills())
			{
				if (skill.getMaxRange() == 2 && skill.getBaseValue("ActionPointCost") >= this.MinBaseAPCost && skill.m.ActionPointCost > 1)
					skill.m.ActionPointCost = ::Math.max(1, skill.m.ActionPointCost - this.APDiscount);
			}
			return;
		}
	}
};
