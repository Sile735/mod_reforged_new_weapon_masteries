// =====================================================================================================
// Cleaver rework - shared rules and numbers
// =====================================================================================================
// Design: the cleaver is the weapon of mangling. Bleeding piles up hit after hit, and Mauler turns a deep enough
// pile into maiming injuries that only Mauler can inflict.
//
//  T2 Sanguinary     - unchanged (Reforged).
//  T4 Cleaver Mastery - Reforged's mastery without its extra Bleeding stack (25% less Fatigue, Bloodlust, half
//                     Disarm penalty, Gouge injury threshold, no Voulge adjacency penalty).
//  T6 Mauler         - cleaver hits apply 2 extra Bleeding stacks (Reforged: 1, plus a 33% injury chance at 3+ stacks,
//                     both replaced). When a hit leaves the target at 6 / 9 / 12 or more Bleeding stacks, it suffers
//                     a random Mauler injury it does not have yet (Mauled Injuries, MaulerInjuries below).
//
// Mauler injuries are real temporary injuries (scripts/skills/injury/nwm_*): they follow the usual rules
// (no effect on characters immune to injuries, healing days for your bros) and are never inflicted any other way.
// =====================================================================================================

::NWM.Cleaver <- {
	// A whip (Battle Whip and its named versions): gets Flog with Mauler
	function isWhip( _item )
	{
		return !::MSU.isNull(_item) && _item.isItemType(::Const.Items.ItemType.Weapon) && _item.getID().find("whip") != null;
	}


	// ---- Numbers (all tunable here)
	MaulerBleedStacks = 2,			// extra Bleeding stacks per cleaver hit
	MaulerInjuryThresholds = [6, 9, 12],	// Bleeding stacks for the 1st, 2nd and 3rd Mauler injury
	// Flog (Mauler, whips): lash one of your own brothers
	FlogAPCost = 4,
	FlogFatigueCost = 10,
	FlogMaxRange = 3,
	FlogDamageMin = 1,				// damage that ignores armor
	FlogDamageMax = 3,
	FlogBleedStacks = 3,			// Bleeding stacks (no minimum damage needed)
	FlogMoraleResolveMult = 0.75,	// rally check to Steady gets this share of the user's Resolve as a bonus

	SeveredCollarbonePerStack = 0.02,	// Severed Collarbone: -2% Melee Skill and Melee Defense per Bleeding stack (-20% at 10)
	// All Mauler injuries scale with the character's Bleeding stacks (the values here are per stack; x10 = the value
	// at 10 stacks) and do nothing without Bleeding
	OpenNeckWoundDamagePerStack = 0.1,	// Open Neck Wound: damage at the end of each turn (rounded; 1 at 10 stacks)
	OpenNeckWoundHeadPerStack = 0.02,	// Open Neck Wound: more damage taken from hits to the head (+20% at 10)
	SevereLacerationsPerStack = 0.5,	// Severe Lacerations: minus this to every attribute (rounded down; -5 at 10)

	// The Mauler injuries, picked at random among those the target does not have yet
	MaulerInjuries = [
		{ ID = "injury.nwm_severed_collarbone", Script = "scripts/skills/injury/nwm_severed_collarbone_injury" },
		{ ID = "injury.nwm_open_neck_wound", Script = "scripts/skills/injury/nwm_open_neck_wound_injury" },
		{ ID = "injury.nwm_severe_lacerations", Script = "scripts/skills/injury/nwm_severe_lacerations_injury" }
	],

	// ---- Checks

	// Bleeding stacks on _actor (Reforged: one effect with m.Stacks; other mods may stack separate effects)
	function getBleedStacks( _actor )
	{
		local bleeding = _actor.getSkills().getAllSkillsByID("effects.bleeding");
		if (bleeding.len() == 0)
			return 0;
		return bleeding.len() == 1 ? bleeding[0].m.Stacks : bleeding.len();
	}

	// The Mauler injuries _actor does not have yet
	function getMissingMaulerInjuries( _actor )
	{
		local ret = [];
		foreach (inj in this.MaulerInjuries)
		{
			if (!_actor.getSkills().hasSkill(inj.ID))
				ret.push(inj);
		}
		return ret;
	}

	// Inflicts every Mauler injury _target has earned by its Bleeding stacks: one per threshold reached
	// (MaulerInjuryThresholds), counting the Mauler injuries it already has. Called by Mauler after a hit (perk_rf_mauler.nut).
	function applyMaulerInjuries( _target )
	{
		if (!_target.isAlive() || _target.isDying() || !_target.getCurrentProperties().IsAffectedByInjuries)
			return;

		local stacks = this.getBleedStacks(_target);
		local missing = this.getMissingMaulerInjuries(_target);
		local owned = this.MaulerInjuries.len() - missing.len();

		while (missing.len() != 0 && owned < this.MaulerInjuryThresholds.len() && stacks >= this.MaulerInjuryThresholds[owned])
		{
			local pick = missing.remove(::Math.rand(0, missing.len() - 1));
			local injury = ::new(pick.Script);
			if (!injury.isValid(_target))
				continue;

			_target.getSkills().add(injury);
			owned++;

			// Same follow-up as a vanilla injury
			if (_target.isPlayerControlled() && ::isKindOf(_target, "player"))
				_target.worsenMood(::Const.MoodChange.Injury, "Suffered an injury");

			if (_target.isPlayerControlled() || !_target.isHiddenToPlayer())
				::Tactical.EventLog.logEx(::Const.UI.getColorizedEntityName(_target) + "\'s mangled flesh gives way: suffers " + injury.getNameOnly() + "!");
		}

		// Adding Bleeding stacks does not refresh the character's attributes; Severed Collarbone scales with them
		_target.getSkills().update();
	}

	// An attack Mauler works with: a cutting attack made with a cleaver (same rule as Reforged's Mauler)
	function isMaulerAttack( _skill )
	{
		if (_skill == null || !_skill.isAttack() || !_skill.getDamageType().contains(::Const.Damage.DamageType.Cutting))
			return false;

		local weapon = _skill.getItem();
		return ::MSU.isKindOf(weapon, "weapon") && weapon.isWeaponType(::Const.Items.WeaponType.Cleaver);
	}
};
