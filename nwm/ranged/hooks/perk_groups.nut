// Hybridization moves from the Throwing group (tier 3) to the Ranged Combat group (tier 1).
// Done on the finished perk groups (AfterHooks, after Reforged created them), not by hooking the group scripts:
// other mods replace those outright (Bombs Reforged rewrites the Throwing group with Hybridization at tier 3), and a
// hook would then depend on the load order.
::NWM.AfterHooks.push(function() {
	local perkDef = ::Const.Perks.findById("perk.rf_hybridization");

	foreach (row in ::DynamicPerks.PerkGroups.findById("pg.rf_throwing").getTree())
	{
		local idx = row.find("perk.rf_hybridization");
		if (idx != null)
			row.remove(idx);
	}
	::DynamicPerks.Perks.__removePerkGroupFromPerkDef("pg.rf_throwing", perkDef);

	local ranged = ::DynamicPerks.PerkGroups.findById("pg.rf_ranged").getTree();
	if (ranged[0].find("perk.rf_hybridization") == null)
		ranged[0].push("perk.rf_hybridization");
	::DynamicPerks.Perks.__addPerkGroupToPerkDef("pg.rf_ranged", perkDef);
});
