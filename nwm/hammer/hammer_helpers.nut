// =====================================================================================================
// Hammer rework - shared rules and numbers
// =====================================================================================================
// Design: the hammer is the weapon that breaks heavy armor. Every hit plants your feet (Steadfast), the armor
// skills plant them twice as deep, and the armor you crush loads up a finisher that takes everything you have left.
//
//  T3 Rattle        - hammer hits apply Rattled (-3 Reach, up to 2 stacks, until the end of the target's next turn).
//                     Each hammer attack that hits grants Steadfast (-5% damage taken per stack, up to 6 stacks,
//                     lasting 2 turns, renewed on every gain). Destroy Armor and Demolish Armor grant 2 stacks.
//  T4 Hammer Mastery - Reforged's mastery as it is (25% less Fatigue, +33% armor damage and Dented Armor for
//                     Destroy / Demolish Armor, no Polehammer adjacency penalty, Pummel for two-handed hammers,
//                     Shatter -5% instead of -10% chance to hit) plus Demolish Armor -1 AP.
//                     Two-handed rider: Staggered inflicted by two-handed hammers lasts 1 extra turn (Smite, Shatter,
//                     Pummel: 2 -> 3 turns).
//  T6 Ironbreaker   - replaces Deep Impact. Counts the armor damage the character deals with hammers during the battle.
//                     Every 120 of it grants a charge of Full Force (scripts/skills/actives/nwm_full_force_skill):
//                     a 1 AP / 25 Fatigue hammer strike that spends all remaining AP, dealing
//                     (weapon roll + 25) x (1 + 8% per AP spent above the first). Always Staggers on a hit; a miss
//                     blocked by the target's shield Staggers and knocks back. Charges stack until the end of the battle.
// =====================================================================================================

::NWM.Hammer <- {
	// ---- Numbers (all tunable here)
	RattledMaxStacks = 2,				// Rattled: -3 Reach per stack (Reforged's ReachModifier)
	SteadfastDamageTakenPerStack = 0.05,
	SteadfastMaxStacks = 6,
	SteadfastDurationTurns = 2,			// turns of the character; renewed whenever stacks are gained
	SteadfastStacksArmorSkills = 2,		// Destroy / Demolish Armor hitting: stacks instead of 1
	MasteryDemolishAPDiscount = 1,		// Hammer Mastery: Demolish Armor 6 -> 5 AP (stacks with Polearm Mastery)
	MasteryStaggerExtraTurns = 1,		// Hammer Mastery, two-handed: Staggered lasts 2 -> 3 turns
	FullForceArmorDamagePerCharge = 120,	// Ironbreaker: a Full Force charge for every this much hammer armor damage
	FullForceFlatDamage = 25,			// Full Force: added to the damage roll
	FullForceDamagePerExtraAP = 0.08,	// Full Force: more damage per AP spent above the first (DamageTotalMult)

	// Sound of a new Full Force charge (playChargeSound)
	ChargeSound = "sounds/nwm_armor_break.wav",	// sounds/ (impact + temple bell + dock bell, ~2.5s, soft-limited)
	ChargeSoundVolume = 1.6,			// x Const.Sound.Volume.Skill (vanilla goes up to x2.25 for big impacts)
	ChargeSoundDelay = 250,				// ms after the hit, so it rings out after the regular hit sound instead of over it

	// Full Force impact (playFullForceImpact). Everything scales with the AP spent above the first: minimum at 0,
	// full at FullForceImpactFullAP or more.
	FullForceImpactFullAP = 8,
	FullForceQuakeMin = 4.0,			// camera quake intensity, like Hardened's Full Force (fire mortar uses 6)
	FullForceQuakeMax = 8.0,
	FullForceDustMin = 4,				// multiplier on the dust burst's particle counts
	FullForceDustMax = 12,
	FullForceImpactSounds = [			// layered over the skill's own hit sound
		"sounds/combat/smash_hit_01.wav",
		"sounds/combat/smash_hit_02.wav",
		"sounds/combat/smash_hit_03.wav"
	],
	FullForceImpactVolume = 2.0,		// x Const.Sound.Volume.Skill

	// ---- State
	StaggerWindowUserID = null,			// ID of the character using a two-handed hammer attack with Hammer Mastery right now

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

	// Any attack made with a two-handed hammer (Two-Handed Hammer, Mallet, Skull Hammer, Polehammer)
	function isTwoHandedHammerAttack( _skill )
	{
		if (_skill == null || !_skill.isAttack())
			return false;

		local item = _skill.getItem();
		return this.isHammer(item) && item.isItemType(::Const.Items.ItemType.TwoHanded);
	}

	function isHammer( _item )
	{
		return !::MSU.isNull(_item) && _item.isItemType(::Const.Items.ItemType.Weapon) && _item.isWeaponType(::Const.Items.WeaponType.Hammer);
	}

	// ---- Feedback

	// Sound of a new Full Force charge (impact + bell, played once per hit that gains charges, by Ironbreaker).
	// Delayed by ChargeSoundDelay so it doesn't drown in the weapon's own hit sound. Virtual time, like
	// Reforged's Rebuke delay, so it stays in step with the combat speed. The position is taken now, because the
	// target may have died or been knocked back by the time the sound plays.
	// _target: the entity the sound comes from (the one hit, or the attacker if that one already left the map)
	function playChargeSound( _target )
	{
		if (!_target.isPlacedOnMap() || !_target.getTile().IsVisibleForPlayer)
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

	// Full Force landing: an extra heavy impact sound, a burst of dust from the target's tile and a camera quake,
	// all growing with the AP spent above the first. Idea from Hardened's Full Force (dust burst + quake scaled by the
	// AP spent); the particle definition below is our own, built from the game's ash brushes.
	// Only shown when the player can see the tile. _tile is taken before the attack: the target may be dead now.
	function playFullForceImpact( _tile, _extraAP )
	{
		if (_tile == null || !_tile.IsVisibleForPlayer)
			return;

		local t = ::Math.minf(1.0, ::Math.maxf(0.0, _extraAP.tofloat() / this.FullForceImpactFullAP));

		::Sound.play(::MSU.Array.rand(this.FullForceImpactSounds), ::Const.Sound.Volume.Skill * this.FullForceImpactVolume, _tile.Pos);

		local dust = this.FullForceDustMin + (this.FullForceDustMax - this.FullForceDustMin) * t;
		foreach (entry in this.FullForceDust)
		{
			::Tactical.spawnParticleEffect(false, entry.Brushes, _tile, entry.Delay, ::Math.round(entry.Quantity * dust), ::Math.round(entry.LifeTimeQuantity * dust), ::Math.round(entry.SpawnRate * dust), entry.Stages, ::createVec(0, 0));
		}

		::Tactical.getCamera().quake(::createVec(0, -1.0), this.FullForceQuakeMin + (this.FullForceQuakeMax - this.FullForceQuakeMin) * t, 0.16, 0.35);
	}

	// Dust and grit thrown up around the target, rising and fading (particle counts are multiplied, see above)
	FullForceDust = [
		{
			Delay = 0,
			Quantity = 10,
			LifeTimeQuantity = 10,
			SpawnRate = 100,
			Brushes = ["ash_01", "ash_02", "ash_light_01", "ash_light_02"],
			Stages = [
				{	// burst outwards from the hit
					LifeTimeMin = 0.2, LifeTimeMax = 0.35,
					ColorMin = ::createColor("d8c8a800"), ColorMax = ::createColor("ffffff00"),
					ScaleMin = 0.3, ScaleMax = 0.45,
					RotationMin = 0, RotationMax = 359,
					VelocityMin = 120, VelocityMax = 200,
					DirectionMin = ::createVec(-1.0, -0.3), DirectionMax = ::createVec(1.0, 0.4),
					SpawnOffsetMin = ::createVec(-40, -50), SpawnOffsetMax = ::createVec(40, 30),
					ForceMin = ::createVec(0, 40), ForceMax = ::createVec(0, 60)
				},
				{	// thick cloud
					LifeTimeMin = 0.3, LifeTimeMax = 0.5,
					ColorMin = ::createColor("d8c8a8ff"), ColorMax = ::createColor("ffffffff"),
					ScaleMin = 0.45, ScaleMax = 0.6,
					RotationMin = 0, RotationMax = 359,
					VelocityMin = 40, VelocityMax = 70,
					DirectionMin = ::createVec(-0.6, -0.2), DirectionMax = ::createVec(0.6, 0.3),
					ForceMin = ::createVec(0, 40), ForceMax = ::createVec(0, 50)
				},
				{	// settles and fades
					LifeTimeMin = 0.6, LifeTimeMax = 0.9,
					ColorMin = ::createColor("d8c8a800"), ColorMax = ::createColor("ffffff00"),
					ScaleMin = 0.6, ScaleMax = 0.8,
					RotationMin = 0, RotationMax = 359,
					VelocityMin = 10, VelocityMax = 25,
					DirectionMin = ::createVec(0.0, 0.0), DirectionMax = ::createVec(0.0, 0.0),
					ForceMin = ::createVec(0, 30), ForceMax = ::createVec(0, 40)
				}
			]
		}
	]
};
