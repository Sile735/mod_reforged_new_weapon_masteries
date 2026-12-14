// Fencer can never be picked: the tree shows it greyed out, and lit while Sword Mastery grants it (a fencing sword in
// hand). A Fencer really picked in an older save is refunded once on load; Sword Mastery grants it again when it
// applies. Fencer perks that cannot be refunded (the Old Swordmaster's) are kept.
::NWM.HooksMod.hook("scripts/entity/tactical/player", function(q) {
	q.isPerkUnlockable = @(__original) { function isPerkUnlockable( _id )
	{
		if (_id == "perk.rf_fencer")
			return false;
		return __original(_id);
	}}.isPerkUnlockable;

	q.onDeserialize = @(__original) { function onDeserialize( _in )
	{
		__original(_in);

		local fencer = this.getSkills().getSkillByID("perk.rf_fencer");
		if (fencer != null && fencer.isRefundable())
		{
			fencer.removeSelf();
			this.m.PerkPoints++;
			this.m.PerkPointsSpent = ::Math.max(0, this.m.PerkPointsSpent - 1);
			this.resetPerkTier();
			this.getSkills().collectGarbage(false);
		}

		::NWM.Sword.syncGrantedFencer(this);	// items and skills are both loaded now
	}}.onDeserialize;
});
