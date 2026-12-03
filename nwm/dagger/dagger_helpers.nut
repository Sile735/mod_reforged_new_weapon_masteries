// =====================================================================================================
// Dagger rework - shared rules and numbers
// =====================================================================================================
// Design: four playstyles - the early-game Puncturer, the shield Duelist, the Assassin who darts in and out
// (Northern Daggers) and the finisher who swaps to a Qatal after setting up a Controlled target.
//
//  T1 Between the Ribs - Reforged's perk (+10% damage and +10% armor penetration per ally next to the target)
//                        plus: Puncture costs 4 less Fatigue per ally next to the target, never below 5.
//  T4 Dagger Mastery   - Reforged's perk (25% less Fatigue; Stab, Puncture and Deathblow cost 1 AP less), but
//                        dagger attacks now ALWAYS ignore the target's Reach Advantage (Reforged: only against
//                        targets acting after you this round). Attacks of opportunity included.
//  T7 Swift Stabs      - rework: after a hit with ANY weapon against an enemy that survives, dagger attacks
//                        against that enemy cost 1 AP less (min 2) for the rest of the turn. A miss does not end it.
//                        Northern Daggers gain the Swift Stab skill (scripts/skills/actives/nwm_swift_stab_skill.nut).
//                        The Estoc (the base game's two-handed dagger) is a Northern Dagger, so it gets Swift Stab
//                        through this perk like the others.
//  Deathblow (Qatal)   - its bonus works against every Controlled target (nwm/controlled.nut).
//
// "Ally next to the target" = the target's surround count (actor.getSurroundedCount()): enemies of the target
// next to it, minus the attacker. Stunned characters and characters holding a ranged weapon do not count.
// =====================================================================================================

::NWM.Dagger <- {
	// ---- Numbers (all tunable here)
	RibsPunctureFatiguePerAlly = 4,		// T1: Puncture Fatigue reduction per ally next to the target
	RibsPunctureFatigueMin = 5,			// T1: ...but the final cost never drops below this
	SwiftStabsAPDiscount = 1,			// T7: dagger attacks against the enemy you just hit cost this much less
	SwiftStabsAPMin = 2,				// T7: ...to a minimum of this
	// Swift Stab skill: 4 AP / 20 Fatigue, set in scripts/skills/actives/nwm_swift_stab_skill.nut
	DeathblowDamageMult = 1.33,			// Deathblow against Controlled targets (same as vanilla)
	DeathblowDirectDamageAdd = 0.2,		// ...and this much more damage ignoring armor (same as vanilla)
	// T4: Stab and Swift Stab (Northern Daggers) get +1% armor ignore and +1% damage to armor (percentage points,
	// added to the weapon's own) per this many points of current Initiative over the target. No cap, no penalty.
	MasteryInitiativePerPct = 3,
	MasteryArmorSkillIDs = [
		"actives.stab",				// Knife, Dagger, Rondel, Named and Obsidian Dagger
		"actives.estoc_stab",		// the Estoc's Stab
		"actives.nwm_swift_stab"
	],

	// Qatal Daggers are southern; every other pure dagger is a "Northern Dagger"
	SouthernDaggerIDs = [
		"weapon.qatal_dagger",
		"weapon.named_qatal_dagger"
	],

	// ---- Checks

	// A dagger, including Sword/Dagger hybrids (Notched Blade, Reforged's Ancient Sword)
	function isDagger( _item )
	{
		return !::MSU.isNull(_item) && _item.isItemType(::Const.Items.ItemType.Weapon) && _item.isWeaponType(::Const.Items.WeaponType.Dagger);
	}

	// Knife, Dagger, Rondel Dagger, Named Dagger, Obsidian Dagger and the Estoc (base game two-handed dagger, and its
	// named version): pure daggers (no hybrids) that are not Qatals
	function isNorthernDagger( _item )
	{
		return this.isDagger(_item) && _item.isWeaponType(::Const.Items.WeaponType.Dagger, true, true) && this.SouthernDaggerIDs.find(_item.getID()) == null;
	}

	// T4 Dagger Mastery: a skill that gets the Initiative bonus against armor
	function isMasteryArmorSkill( _skill )
	{
		return _skill != null && this.MasteryArmorSkillIDs.find(_skill.getID()) != null && this.isNorthernDagger(_skill.getItem());
	}

	// T4 Dagger Mastery: the bonus (0.01 = 1%) from _actor's Initiative over _target's. _initiativeAdd is added to the
	// actor's Initiative (used to undo the attack's own Fatigue while it is being made, as vanilla Skewer does).
	function getMasteryArmorBonus( _actor, _target, _initiativeAdd = 0 )
	{
		local gap = _actor.getInitiative() + _initiativeAdd - _target.getInitiative();
		if (gap <= 0)
			return 0.0;
		return ::Math.floor(gap / this.MasteryInitiativePerPct.tofloat()) * 0.01;
	}

	// Gives _item the Swift Stab skill, with the weapon's own armor penetration. Does nothing if it already has it
	// (the perk's onAdded and the game's own equip event can both get here for the same weapon).
	function addSwiftStab( _item )
	{
		foreach (s in _item.getSkills())
		{
			if (s.getID() == "actives.nwm_swift_stab")
				return;
		}

		_item.addSkill(::new("scripts/skills/actives/nwm_swift_stab_skill"));
	}

	// A piercing melee attack made with a dagger (same rule as Reforged's dagger perks)
	function isDaggerAttack( _skill )
	{
		if (_skill == null || !_skill.isAttack() || _skill.isRanged() || !_skill.getDamageType().contains(::Const.Damage.DamageType.Piercing))
			return false;
		return this.isDagger(_skill.getItem());
	}

	// Allies of the attacker next to _target, not counting the attacker (0 if the target cannot be surrounded)
	function getAlliesNextTo( _target )
	{
		if (_target == null || !_target.isPlacedOnMap() || _target.getCurrentProperties().IsImmuneToSurrounding)
			return 0;
		return _target.getSurroundedCount();
	}

	// ---- Ghostlike (Knave): a dash (Swift Stab, Lunge) counts as movement.
	// Called right after the dash lands and before the strike, so the strike itself already gets Ghostlike's bonus
	// against surrounded enemies. Ghostlike's hook (hooks/skills/perks/perk_rf_ghostlike.nut) makes sure the game's own
	// movement events for the teleport cannot mark the same enemies a second time.
	function onDashLanded( _actor )
	{
		local ghostlike = _actor.getSkills().getSkillByID("perk.rf_ghostlike");
		if (ghostlike != null)
			ghostlike.NWM_onDashLanded();
	}

	// Tooltip line for dash skills; only shown to characters with Ghostlike, the only perk it matters for
	function getDashTooltip( _skill, _id )
	{
		if (!_skill.getContainer().getActor().getSkills().hasSkill("perk.rf_ghostlike"))
			return null;
		return {
			id = _id,
			type = "text",
			icon = "ui/icons/special.png",
			text = "The dash counts as movement"
		};
	}
};

// ---- Target-dependent costs (nwm/cost_target.nut)

// T1 Between the Ribs: Puncture costs 4 less Fatigue per ally next to the target, never below 5.
// Applied to the final cost (after Dagger Mastery), so the reduction is exactly what the tooltip says.
::NWM.CostTarget.addFatigueModifier(function( _skill, _target, _cost )
{
	local D = ::NWM.Dagger;
	if (_skill.getID() != "actives.puncture" || _cost <= D.RibsPunctureFatigueMin || !D.isDaggerAttack(_skill))
		return _cost;
	if (!_skill.getContainer().getActor().getSkills().hasSkill("perk.rf_between_the_ribs"))
		return _cost;

	local allies = D.getAlliesNextTo(_target);
	if (allies <= 0)
		return _cost;
	return ::Math.max(D.RibsPunctureFatigueMin, _cost - allies * D.RibsPunctureFatiguePerAlly);
});

// T7 Swift Stabs: dagger attacks against the enemy you just hit cost 1 AP less, to a minimum of 2.
// Main hand only (an offhand dagger does not count).
::NWM.CostTarget.addAPModifier(function( _skill, _target, _cost )
{
	local D = ::NWM.Dagger;
	if (_cost <= D.SwiftStabsAPMin || !D.isDaggerAttack(_skill))
		return _cost;

	local actor = _skill.getContainer().getActor();
	local perk = actor.getSkills().getSkillByID("perk.rf_swift_stabs");
	if (perk == null || !perk.NWM_isChainTarget(_target) || !::MSU.isEqual(_skill.getItem(), actor.getMainhandItem()))
		return _cost;
	return ::Math.max(D.SwiftStabsAPMin, _cost - D.SwiftStabsAPDiscount);
});
