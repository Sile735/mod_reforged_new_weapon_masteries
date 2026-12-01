// Heavy Hand: perk definition, name, description, and its place at tier 3 of the Throwing group.
local T = ::NWM.Throwing;

::Const.Strings.PerkName.NWM_HeavyHand <- "Heavy Hand";
::Const.Strings.PerkDescription.NWM_HeavyHand <- "Throwing attacks hit harder the stronger your arm.";	// replaced at first world init

::DynamicPerks.Perks.addPerks([
	{
		ID = "perk.nwm_heavy_hand",
		Script = "scripts/skills/perks/perk_nwm_heavy_hand",
		Name = ::Const.Strings.PerkName.NWM_HeavyHand,
		Tooltip = ::Const.Strings.PerkDescription.NWM_HeavyHand,
		Icon = "ui/perks/perk_nwm_heavy_hand.png",
		IconDisabled = "ui/perks/perk_nwm_heavy_hand_sw.png"
	}
]);

// Tier 3 of the Throwing group (where Hybridization was). Done on the finished group (like Hybridization's move, nwm/ranged/hooks/perk_groups.nut),
// so mods that rewrite the group (Bombs Reforged) cannot drop it.
::NWM.AfterHooks.push(function() {
	local tree = ::DynamicPerks.PerkGroups.findById("pg.rf_throwing").getTree();
	if (tree[2].find("perk.nwm_heavy_hand") == null)
		tree[2].push("perk.nwm_heavy_hand");
	::DynamicPerks.Perks.__addPerkGroupToPerkDef("pg.rf_throwing", ::Const.Perks.findById("perk.nwm_heavy_hand"));
});

::NWM.FirstWorldInit.push(function() {
	local description = ::UPD.getDescription({
		Fluff = "A javelin thrown with the whole body lands like a hammer.",
		Requirement = "Throwing Weapon",
		Effects = [
			{
				Type = ::UPD.EffectType.Passive,
				Description = [
					"Throwing attacks deal " + ::MSU.Text.colorPositive("+1%") + " damage per " + ::MSU.Text.colorPositive(T.HeavyHandMeleeSkillPerPct) + " points of [Melee Skill|Concept.MeleeSkill]."
				]
			},
			{
				Type = ::UPD.EffectType.Active,
				Description = [
					"Unlocks the [$ $|Skill+nwm_heavy_throw_skill] skill for throwing weapons (not slings): a throw costing " + ::MSU.Text.colorNegative(T.HeavyThrowAP) + " [Action Points|Concept.ActionPoints] and " + ::MSU.Text.colorNegative(T.HeavyThrowFatigue) + " [Fatigue|Concept.Fatigue] that ignores " + ::MSU.Text.colorPositive("+" + ::Math.round(T.HeavyThrowDirectDamageAdd * 100) + "%") + " more armor and may knock the target back " + ::MSU.Text.colorPositive(1) + " tile.",
					"Knockback chance: " + ::MSU.Text.colorPositive(T.HeavyThrowKnockbackMeleeMult + "x") + " your [Melee Skill|Concept.MeleeSkill] minus the target\'s [Ranged Defense|Concept.RangeDefense]. After a knockback, a chance of " + ::MSU.Text.colorPositive(T.HeavyThrowSecondKnockbackMeleeMult + "x") + " your [Melee Skill|Concept.MeleeSkill] minus their [Ranged Defense|Concept.RangeDefense] to knock it back " + ::MSU.Text.colorPositive(1) + " more tile.",
					"If there is no room to knock the target back, it is [dazed|Skill+dazed_effect] instead, and an enemy blocking the way is [staggered|Skill+staggered_effect]."
				]
			}
		]
	});
	::UPD.setDescription("perk.nwm_heavy_hand", "NWM_HeavyHand", ::Reforged.Mod.Tooltips.parseString(description));
});
