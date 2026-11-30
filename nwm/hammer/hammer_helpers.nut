// =====================================================================================================
// Hammer rework - shared rules and numbers
// =====================================================================================================
// Design: the hammer is the weapon that breaks heavy armor and gains tempo and footing from it. Instead of
// separate one-handed / two-handed riders, the rules favor the weaker hammers on their own:
//   - Steadfast counts attacks, and one-handed hammers attack most often;
//   - only Destroy Armor / Demolish Armor (1H hammers, Polehammer, Halberd) give the bonus stacks on a break;
//   - Ironbreaker's discount applies to every hammer's main attack too (Batter, Smite, the Polehammer's Batter).
//
//  T3 Rattle        - hammer hits apply Rattled (-3 Reach, up to 2 stacks, until the end of the target's next turn).
//                     Each hammer attack that hits grants Steadfast (-5% damage taken per stack, up to 4 stacks,
//                     until your next turn). A full armor break with Destroy / Demolish Armor grants 2 stacks.
//  T4 Hammer Mastery - Reforged's mastery (25% less Fatigue, +33% armor damage and Dented Armor for Destroy /
//                     Demolish Armor, no Polehammer adjacency penalty) plus Demolish Armor -1 AP.
//                     Moved away: Pummel and Shatter's +5% chance to hit (both now in Ironbreaker).
//                     Two-handed rider: Staggered inflicted by two-handed hammers lasts 1 extra turn (Smite, Shatter,
//                     Pummel: 2 -> 3 turns).
//  T6 Ironbreaker   - replaces Deep Impact. A full armor break makes the next eligible hammer skill cost
//                     3 AP less, at 50% damage and 50% Fatigue. Once per turn. Breaks from attacks of opportunity
//                     and Rebuke count too; their discount waits for your next turn.
//                     Every full armor break also drives the blow through: the wearer takes 25% of the armor damage
//                     of that hit as damage ignoring armor, on the same body part (x the head multiplier on a head
//                     break). Additional Fur Padding on the broken body armor stops it.
//                     Two-handed hammers gain Pummel, and Shatter gets +5% chance to hit.
//
// "Full armor break" = a hammer hit takes a head or body armor piece with at least ArmorBreakMinDurability maximum
// durability down to 0 (see isArmorBreak).
// =====================================================================================================

::NWM.Hammer <- {
	// ---- Numbers (all tunable here)
	ArmorBreakMinDurability = 150,		// minimum maximum durability of an armor piece for a break to count
	RattledMaxStacks = 2,				// Rattled: -3 Reach per stack (Reforged's ReachModifier)
	SteadfastDamageTakenPerStack = 0.05,
	SteadfastMaxStacks = 4,
	SteadfastStacksOnBreak = 2,			// Destroy / Demolish Armor breaking an armor piece: stacks instead of 1
	MasteryDemolishAPDiscount = 1,		// Hammer Mastery: Demolish Armor 6 -> 5 AP (stacks with Polearm Mastery)
	MasteryStaggerExtraTurns = 1,		// Hammer Mastery, two-handed: Staggered lasts 2 -> 3 turns
	IronbreakerAPDiscount = 3,
	IronbreakerDamageMult = 0.5,
	IronbreakerFatigueMult = 0.5,
	IronbreakerBreakDamagePct = 0.25,	// a full armor break deals this share of the hit's armor damage to Hitpoints
										// (tested in the fight simulator against 15% and 20%)
	ShatterHitChanceBonus = 5,			// Ironbreaker, two-handed: Shatter -10% -> -5% chance to hit

	ArmorBreakSound = "sounds/nwm_armor_break.wav",	// sounds/ (impact + temple bell + dock bell, ~2.5s, soft-limited)
	ArmorBreakSoundVolume = 1.6,		// x Const.Sound.Volume.Skill (vanilla goes up to x2.25 for big impacts)
	ArmorBreakSoundDelay = 250,			// ms after the hit, so it rings out after the regular hit sound instead of over it

	// ---- State
	StaggerWindowUserID = null,			// ID of the character using a two-handed hammer attack with Hammer Mastery right now

	// Skills that make an armor break worth 2 Steadfast stacks (Rattle)
	ArmorSkills = [
		"actives.crush_armor",		// Destroy Armor (one-handed hammers)
		"actives.demolish_armor"	// Demolish Armor (Polehammer, Halberd)
	],

	// Body armor attachments that stop Ironbreaker's break damage (the padding soaks up the blow)
	PaddingUpgradeIDs = [
		"armor_upgrade.additional_padding"	// Additional Fur Padding
	],

	// Skills that Ironbreaker's discount applies to (only when used with a hammer, see isIronbreakerSkill)
	IronbreakerSkills = [
		"actives.hammer",			// Batter of one-handed hammers
		"actives.smite",			// Smite (Two-Handed Hammer, Mallet, Skull Hammer)
		"actives.batter",			// Batter of the Polehammer
		"actives.crush_armor",		// Destroy Armor
		"actives.demolish_armor",	// Demolish Armor
		"actives.shatter",			// Shatter
		"actives.rf_pummel",		// Pummel (Reforged)
		"actives.split_shield"		// Split Shield (Axehammer, two-handed hammers)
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

	// Whether this hit took a big enough armor piece of _target down to 0. Called from onTargetHit, i.e. after the
	// damage was applied: the armor item stays equipped at 0 durability, so it can still be read here.
	// _damageInflictedArmor > 0 makes sure the piece still had durability before this hit.
	function isArmorBreak( _target, _bodyPart, _damageInflictedArmor )
	{
		if (_damageInflictedArmor <= 0)
			return false;

		local armor = _bodyPart == ::Const.BodyPart.Head ? _target.getHeadItem() : _target.getBodyItem();
		return armor != null && armor.getArmor() <= 0 && armor.getArmorMax() >= this.ArmorBreakMinDurability;
	}

	// Whether the armor piece on _bodyPart carries padding that stops Ironbreaker's break damage. Only body armor
	// takes attachments.
	function hasBreakPadding( _target, _bodyPart )
	{
		if (_bodyPart != ::Const.BodyPart.Body)
			return false;

		local armor = _target.getBodyItem();
		if (armor == null || armor.getUpgrade() == null)
			return false;

		return this.PaddingUpgradeIDs.find(armor.getUpgrade().getID()) != null;
	}

	// Ironbreaker's break damage, landing together with the break sound (scheduled by the perk, see
	// perk_rf_deep_impact.nut). Built like vanilla bleeding: damage that ignores armor, no fatality, no injury
	// roll. _data: Attacker, Target, Perk (passed as the damaging skill), BodyPart, BodyDamageMult, Damage.
	function dealBreakDamage( _data )
	{
		local target = _data.Target;
		if (!target.isAlive() || !target.isPlacedOnMap())
			return;

		local hitInfo = clone ::Const.Tactical.HitInfo;
		hitInfo.DamageRegular = _data.Damage;
		hitInfo.DamageDirect = 1.0;
		hitInfo.BodyPart = _data.BodyPart;
		hitInfo.BodyDamageMult = _data.BodyDamageMult;
		hitInfo.FatalityChanceMult = 0.0;

		// Names first: the target may die from this
		local isVisible = !target.isHiddenToPlayer();
		local targetName = ::Const.UI.getColorizedEntityName(target);
		target.onDamageReceived(_data.Attacker, _data.Perk, hitInfo);

		if (isVisible && hitInfo.DamageInflictedHitpoints > 0)
			::Tactical.EventLog.log("The blow drives through the shattered armor: " + targetName + " takes " + ::MSU.Text.colorNegative(hitInfo.DamageInflictedHitpoints) + " damage");
	}

	// Whether Ironbreaker's discount can apply to _skill (eligible skill, used with a hammer)
	function isIronbreakerSkill( _skill )
	{
		return this.IronbreakerSkills.find(_skill.getID()) != null && this.isHammer(_skill.getItem());
	}

	// Whether Ironbreaker's discount currently applies to _skill: its owner has a ready discount
	function isIronbreakerDiscounted( _skill )
	{
		if (_skill.getContainer() == null || !this.isIronbreakerSkill(_skill))
			return false;

		local perk = _skill.getContainer().getSkillByID("perk.rf_deep_impact");
		return perk != null && perk.m.NWM_IsDiscountReady;
	}

	// ---- Feedback

	// Sound of a full armor break (played once per break, see Rattle / Ironbreaker).
	// Delayed by ArmorBreakSoundDelay so it doesn't drown in the weapon's own hit sound. Virtual time, like
	// Reforged's Rebuke delay, so it stays in step with the combat speed. The position is taken now, because the
	// target may have died or been knocked back by the time the sound plays.
	function playArmorBreakSound( _target )
	{
		if (!_target.isPlacedOnMap() || !_target.getTile().IsVisibleForPlayer)
			return;

		local data = {
			Sound = this.ArmorBreakSound,
			Volume = ::Const.Sound.Volume.Skill * this.ArmorBreakSoundVolume,
			Pos = _target.getPos()
		};
		::Time.scheduleEvent(::TimeUnit.Virtual, this.ArmorBreakSoundDelay, function( _d ) {
			::Sound.play(_d.Sound, _d.Volume, _d.Pos);
		}, data);
	}
};
