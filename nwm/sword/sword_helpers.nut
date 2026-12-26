// =====================================================================================================
// Sword rework - fencing swords, Fencer and Passing Step
// =====================================================================================================
//  Fencing swords (Rapier, Estoc and their named versions, i.e. every RF_Fencing weapon):
//    - Sword Thrust and Lunge: +10% chance to hit for player characters (Reforged: 0% / -10%). Enemies stay at +0%,
//      as in Reforged, whose hit modifier on these two skills only ever applied to player characters.
//    - Sword Thrust, Lunge and Riposte build up 20% less Fatigue (was Fencer's; now every wielder).
//  Fencer:
//    - Reforged's Fencer (Perforate, 20% less Fatigue, +10% to hit with Lunge and Skewer), combined with the
//      fencing swords' own bonuses above without stacking: the other skills (Skewer, Perforate) get 20% less
//      Fatigue and Skewer gets +10% (nwm/sword/hooks/skills/perk_rf_fencer.nut). No AP or Lunge range riders.
//    - Its special perk group is gone. Fencer sits in the Sword group at tier 7 (next to En Garde), always locked:
//      it cannot be picked. Sword Mastery grants it while a fencing sword is wielded, and the tree then shows it
//      as owned. A granted Fencer is not saved and cannot be refunded.
//    - A Fencer that was really picked in an older save is refunded once when the save is loaded.
//      Fencer perks that are not refundable (the Old Swordmaster's) are kept and work as before.
//  Passing Step (Sword Mastery):
//    - Unlocked by a successful sword attack against an ADJACENT enemy; no damage type requirement any more
//      (Reforged: a cutting attack). Lunge works: it strikes after landing next to its target.
//    - The landing of a dash that just unlocked it (Lunge) no longer closes it again.
//  Tempo rider - Strike First:
//    - While Riposte is active, an adjacent enemy's melee attack on its own turn rolls first:
//      chance = own Initiative + 10 - attacker's Initiative, 0% to 95% (current Initiative, as on the character sheet).
//    - On success the riposting character makes its free attack before the enemy attack starts. If that kills the
//      attacker, the attack never happens. Otherwise it goes on, and missing does not give a second counter-attack.
//    - Rolled once per skill use, against the attack's main target. Works for everyone with Tempo (enemies too).
// =====================================================================================================

::NWM.Sword <- {
	// ---- Numbers (all tunable here)
	FencingHitChance = 10,			// Sword Thrust and Lunge, player characters only
	FencingFatigueMult = 0.8,		// Sword Thrust, Lunge and Riposte of fencing swords
	FencingSkills = ["actives.rf_sword_thrust", "actives.lunge", "actives.riposte"],	// get FencingFatigueMult from the sword
	FencerHitSkills = ["actives.skewer"],		// Fencer's +10% chance to hit (Reforged: Lunge and Skewer; Lunge has it from the sword)
	StrikeFirstBonus = 10,			// Tempo rider: added to the riposting character's Initiative
	StrikeFirstMaxChance = 95,

	function getStrikeFirstChance( _defender, _attacker )
	{
		return ::Math.max(0, ::Math.min(this.StrikeFirstMaxChance, _defender.getInitiative() + this.StrikeFirstBonus - _attacker.getInitiative()));
	}

	// Called at the start of _skill.use(), before the attacker pays for it. Returns true when the defender struck first.
	function tryStrikeFirst( _skill, _targetTile, _forFree )
	{
		if (_targetTile == null || ::MSU.isNull(_skill.getContainer()) || !_skill.isAttack() || _skill.isRanged() || !_skill.isTargeted() || _skill.isIgnoringRiposte() || !_targetTile.IsOccupiedByActor)
			return false;

		local user = _skill.getContainer().getActor();
		local target = _targetTile.getEntity();
		if (::MSU.isNull(user) || ::MSU.isNull(target) || !user.isAlive() || !target.isAlive() || !user.isPlacedOnMap() || !target.isPlacedOnMap())
			return false;
		if (!::Tactical.TurnSequenceBar.isActiveEntity(user) || user.isAlliedWith(target) || user.getTile().getDistanceTo(_targetTile) != 1)
			return false;

		local props = target.getCurrentProperties();
		if (!props.IsRiposting || props.IsStunned)
			return false;
		local tempo = target.getSkills().getSkillByID("perk.rf_tempo");
		if (tempo == null || !tempo.isEnabled())
			return false;
		local counter = target.getSkills().getAttackOfOpportunity();
		if (counter == null)
			return false;

		// The attacker's own use() counts this skill use (unless it is free); the normal Riposte after a miss checks
		// against that number, so setting it here allows only one counter-attack per enemy attack.
		local skillCounter = _forFree ? ::Const.SkillCounter : ::Const.SkillCounter + 1;
		if (target.m.RiposteSkillCounter == skillCounter)
			return false;

		local chance = this.getStrikeFirstChance(target, user);
		if (chance <= 0)
			return false;
		local roll = ::Math.rand(1, 100);
		if (roll > chance)
			return false;

		target.m.RiposteSkillCounter = skillCounter;
		local tagged = false;
		if (!target.isHiddenToPlayer())
		{
			// With Compact Combat Log the note goes into the counter-attack's own line; without it, a line of its own
			tagged = this.tagStrikeFirstInCompactLog(target, user, chance, roll);
			if (!tagged)
				::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(target) + " strikes first (Chance: " + chance + ", Rolled: " + roll + ")");
		}
		counter.useForFree(user.getTile());
		if (tagged)
			::CompactLog.clearAttackTag(target);
		return true;
	}

	// Compact Combat Log (0.7.5+): "strikes first" in the line of the counter-attack, the numbers in its tooltip.
	// Returns false when that mod is missing, too old or switched off.
	function tagStrikeFirstInCompactLog( _defender, _attacker, _chance, _roll )
	{
		if (!("CompactLog" in ::getroottable()) || !("tagNextAttack" in ::CompactLog) || !("clearAttackTag" in ::CompactLog))
			return false;

		local own = _defender.getInitiative();
		local theirs = _attacker.getInitiative();
		local sum = own + " + " + this.StrikeFirstBonus + " - " + theirs + " = " + (own + this.StrikeFirstBonus - theirs);
		local raw = own + this.StrikeFirstBonus - theirs;
		if (raw > this.StrikeFirstMaxChance)
			sum += ", maximum " + this.StrikeFirstMaxChance;
		local dice = "Text" in ::CompactLog && "Dice" in ::CompactLog.Text ? ::CompactLog.Text.Dice : "ui/icons/special.png";
		return ::CompactLog.tagNextAttack(_defender, {
			Label = "strikes first",
			Icon = "ui/icons/initiative.png",
			Title = _defender.getName() + ": Tempo, strike first",
			Lines = [
				{ Icon = "ui/icons/initiative.png", Text = "Initiative " + own },
				{ Icon = "ui/icons/initiative.png", Text = "Attacker's Initiative " + theirs + " (" + _attacker.getName() + ")" },
				{ Icon = "ui/icons/hitchance.png", Text = "Chance " + _chance + "%: " + sum },
				{ Icon = dice, Text = "Roll: " + _roll + " (strikes first on " + _chance + " or lower)" }
			]
		});
	}

	function isFencingWeapon( _item )
	{
		return !::MSU.isNull(_item) && _item.isItemType(::Const.Items.ItemType.Weapon) && _item.isItemType(::Const.Items.ItemType.RF_Fencing);
	}

	// Adds or removes the Fencer that Sword Mastery grants, depending on the weapon in hand.
	// _leavingItem: an item that is being unequipped right now (still in its slot while this runs).
	// _allowAdd: false during skill updates. Unequipping updates the skills once while the weapon is still in its
	// slot, so adding there would bring Fencer back right after the unequip removed it.
	function isGrantedFencer( _skill )
	{
		return "NWM_IsGranted" in _skill.m && _skill.m.NWM_IsGranted;
	}

	// Stack Based Skills replaces removeSelf with a version that only takes away a saved copy of the perk, so the
	// unsaved granted Fencer would never leave; remove it as the unsaved copy it is.
	function removeGrantedFencer( _skill )
	{
		if ("removeSelfByStack" in _skill)
			_skill.removeSelfByStack(false);
		else
			_skill.removeSelf();
	}

	function syncGrantedFencer( _actor, _leavingItem = null, _allowAdd = true )
	{
		if (::MSU.isNull(_actor) || !_actor.isAlive())
			return;
		local skills = _actor.getSkills();
		local weapon = _actor.getMainhandItem();
		local wieldsFencing = skills.hasSkill("perk.mastery.sword") && this.isFencingWeapon(weapon) && (::MSU.isNull(_leavingItem) || weapon != _leavingItem);

		local fencer = skills.getSkillByID("perk.rf_fencer");
		if (fencer != null)
		{
			if (!wieldsFencing && this.isGrantedFencer(fencer))
				this.removeGrantedFencer(fencer);
			return;
		}

		if (wieldsFencing && _allowAdd)
		{
			local granted = ::new("scripts/skills/perks/perk_rf_fencer");
			granted.m.NWM_IsGranted <- true;
			granted.m.IsSerialized = false;
			granted.m.IsRefundable = false;
			skills.add(granted);
		}
	}
};
