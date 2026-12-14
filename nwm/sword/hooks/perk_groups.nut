// Fencer leaves its special perk group (which is removed) and joins the Sword group at tier 7, next to En Garde.
// It is always locked in the tree (nwm/sword/hooks/player.nut): Sword Mastery grants it while a fencing sword is
// wielded. The special group only ever rolled for characters that already had the Sword group, so nobody loses access.
::NWM.AfterHooks.push(function() {
	::DynamicPerks.PerkGroups.remove("pg.special.rf_fencer");

	local tree = ::DynamicPerks.PerkGroups.findById("pg.rf_sword").getTree();
	if (tree[6].find("perk.rf_fencer") == null)
		tree[6].push("perk.rf_fencer");
	::DynamicPerks.Perks.__addPerkGroupToPerkDef("pg.rf_sword", ::Const.Perks.findById("perk.rf_fencer"));
});

// Perk trees are saved perk by perk: brothers from older saves with the Sword group get Fencer added to their tree
// (and keep counting as having the Sword group, which now includes Fencer).
::NWM.HooksMod.hook("scripts/mods/mod_dynamic_perks/classes/perk_tree", function(q) {
	q.onDeserialize = @(__original) { function onDeserialize( _in )
	{
		__original(_in);
		if (this.hasPerk("perk.mastery.sword") && this.hasPerk("perk.rf_tempo") && this.hasPerk("perk.rf_en_garde") && !this.hasPerk("perk.rf_fencer"))
			this.addPerk("perk.rf_fencer", 7);
	}}.onDeserialize;
});
