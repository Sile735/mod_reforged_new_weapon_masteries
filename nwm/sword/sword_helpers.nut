// =====================================================================================================
// Sword rework - fencing swords, Fencer and Passing Step
// =====================================================================================================
//  Fencing swords (Rapier, Epee and their named versions, i.e. every RF_Fencing weapon):
//    - Sword Thrust and Lunge: +10% chance to hit for player characters (Reforged: -20%). Enemies stay at +0%,
//      as in Reforged, whose hit modifier on these two skills only ever applied to player characters.
//    - Sword Thrust, Lunge and Riposte build up 20% less Fatigue (was Fencer's; now every wielder).
//  Fencer:
//    - Keeps only: one-handed fencing sword -1 AP on its skills; two-handed fencing sword +1 Lunge range.
//    - Its special perk group is gone. Fencer sits in the Sword group at tier 7 (next to En Garde), always locked:
//      it cannot be picked. Sword Mastery grants it while a fencing sword is wielded, and the tree then shows it
//      as owned. A granted Fencer is not saved and cannot be refunded.
//    - A Fencer that was really picked in an older save is refunded once when the save is loaded.
//      Fencer perks that are not refundable (the Old Swordmaster's) are kept and work as before.
//  Passing Step (Sword Mastery):
//    - Unlocked by a successful sword attack against an ADJACENT enemy; no damage type requirement any more
//      (Reforged: a cutting attack). Lunge works: it strikes after landing next to its target.
//    - The landing of a dash that just unlocked it (Lunge) no longer closes it again.
// =====================================================================================================

::NWM.Sword <- {
	// ---- Numbers (all tunable here)
	FencingHitChance = 10,			// Sword Thrust and Lunge, player characters only
	FencingFatigueMult = 0.8,		// Sword Thrust, Lunge and Riposte of fencing swords
	FencingSkills = ["actives.rf_sword_thrust", "actives.lunge", "actives.riposte"],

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
