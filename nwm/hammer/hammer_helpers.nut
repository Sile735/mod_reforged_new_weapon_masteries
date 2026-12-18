// =====================================================================================================
// Hammer rework - shared rules and numbers
// =====================================================================================================
// Design: the hammer is the weapon that breaks heavy armor. Every hit plants your feet (Steadfast), the armor
// skills plant them twice as deep, and the armor you crush loads up quick extra blows.
//
//  T3 Rattle        - hammer hits apply Rattled (-3 Reach, up to 2 stacks, until the end of the target's next turn).
//                     Each hammer attack that hits grants Steadfast (-5% damage taken per stack, up to 6 stacks,
//                     each stack lasting 2 turns on its own). Destroy Armor and Demolish Armor grant 2 stacks.
//  T4 Hammer Mastery - Reforged's mastery as it is (25% less Fatigue, +33% armor damage and Dented Armor for
//                     Destroy / Demolish Armor, Pummel for two-handed hammers,
//                     Shatter -5% instead of -10% chance to hit). Its 2-tile discount (nwm/reach_mastery.nut) puts
//                     Demolish Armor at 5 AP on the Polehammer and Halberd.
//  T6 Ironbreaker   - replaces Deep Impact. Counts the armor damage the character deals with hammers during the battle.
//                     Every 120 of it grants a charge of Follow Through (scripts/skills/actives/nwm_follow_through_skill):
//                     a plain hammer hit for 1 AP (one-handed) or 3 AP (two-handed), 5 Fatigue. A miss blocked by the
//                     target's shield Staggers and knocks back.
//                     Charges stack until the end of the battle.
// =====================================================================================================

::NWM.Hammer <- {
	// ---- Numbers (all tunable here)
	RattledMaxStacks = 2,				// Rattled: -3 Reach per stack (Reforged's ReachModifier)
	SteadfastDamageTakenPerStack = 0.05,
	SteadfastMaxStacks = 6,
	SteadfastDurationTurns = 2,			// turns of the character, per stack (each gain has its own timer)
	SteadfastStacksArmorSkills = 2,		// Destroy / Demolish Armor hitting: stacks instead of 1
	FollowThroughArmorDamagePerCharge = 120,	// Ironbreaker: a Follow Through charge for every this much hammer armor damage
	// Follow Through's cost, by hammer (getFollowThroughAPCost). The reach masteries' 2-tile discount only
	// lowers skills that cost more than 5 AP, so it does not touch this one.
	FollowThroughAPCostOneHanded = 1,
	FollowThroughAPCostTwoHanded = 3,
	FollowThroughFatigueCost = 5,
	// The hammer's main attack, which Follow Through copies (first one the weapon has; Sunder is "actives.strike")
	FollowThroughPrimaryAttacks = ["actives.smite", "actives.hammer", "actives.batter", "actives.strike"],		// before Hammer Mastery's 25% less

	// Sound of a new Follow Through charge (playChargeSound)
	ChargeSound = "sounds/nwm_armor_break.wav",	// sounds/ (impact + temple bell + dock bell, ~2.5s, soft-limited)
	ChargeSoundVolume = 1.6,			// x Const.Sound.Volume.Skill (vanilla goes up to x2.25 for big impacts)
	ChargeSoundDelay = 250,				// ms after the hit, so it rings out after the regular hit sound instead of over it

	// Skills that grant 2 Steadfast stacks on a hit (Rattle)
	ArmorSkills = [
		"actives.crush_armor",		// Destroy Armor (one-handed hammers)
		"actives.demolish_armor"	// Demolish Armor (Polehammer, Halberd)
	],

	// ---- Checks

	// A blunt attack made with a hammer (same rule as Reforged's Rattle: the Halberd's Impale does not count)
	function isHammerAttack( _skill )
	{
		if (_skill == null || !_skill.isAttack() || !_skill.getDamageType().contains(::Const.Damage.DamageType.Blunt))
			return false;

		return this.isHammer(_skill.getItem());
	}


	function isHammer( _item )
	{
		return !::MSU.isNull(_item) && _item.isItemType(::Const.Items.ItemType.Weapon) && _item.isWeaponType(::Const.Items.WeaponType.Hammer);
	}

	// Follow Through's AP cost with _item
	function getFollowThroughAPCost( _item )
	{
		return !::MSU.isNull(_item) && _item.isItemType(::Const.Items.ItemType.TwoHanded) ? this.FollowThroughAPCostTwoHanded : this.FollowThroughAPCostOneHanded;
	}

	// ---- Feedback

	// Sound of a new Follow Through charge (impact + bell, played once per hit that gains charges, by Ironbreaker).
	// Delayed by ChargeSoundDelay so it doesn't drown in the weapon's own hit sound. Virtual time, like
	// Reforged's Rebuke delay, so it stays in step with the combat speed. The position is taken now, because the
	// target may have died or been knocked back by the time the sound plays.
	// _target: the entity the sound comes from (the one hit, or the attacker if the hit killed that one). It must be
	// alive: a killed entity can still claim to be on the map, and asking for its tile then crashes the game.
	function playChargeSound( _target )
	{
		if (!_target.isAlive() || _target.isDying() || !_target.isPlacedOnMap() || !_target.getTile().IsVisibleForPlayer)
			return;

		local data = {
			Sound = this.ChargeSound,
			Volume = ::Const.Sound.Volume.Skill * this.ChargeSoundVolume,
			Pos = _target.getPos()
		};
		::Time.scheduleEvent(::TimeUnit.Virtual, this.ChargeSoundDelay, function( _d ) {
			::Sound.play(_d.Sound, _d.Volume, _d.Pos);
		}, data);
	}
};
