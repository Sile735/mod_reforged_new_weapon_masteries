// Perk descriptions of the reworked Mace perks and Executioner (UPD format, like Reforged) and the "Controlled" keyword.
// Everything is applied at first world init, after Reforged has registered its nested-tooltip concepts and set and
// parsed its own perk descriptions (this mod loads after Reforged).
//
// "Controlled" is added as a nested-tooltip concept of Reforged ([Controlled|Concept.NWM_Controlled]) so it can be
// hovered in any text parsed by Reforged. It is inserted directly into Reforged's concept table, because
// ::Reforged.Mod.Tooltips.setTooltips({Concept = {...}}) would replace Reforged's whole concept table.
local M = ::NWM.Mace;
local pct = @(_v) ::MSU.Text.colorPositive(_v + "%");
local pos = @(_v) ::MSU.Text.colorPositive("+" + _v);
local controlled = "[Controlled|Concept.NWM_Controlled]";

local getDescriptions = function()
{
	return [
		{
			ID = "perk.rf_concussive_strikes",
			Key = "RF_ConcussiveStrikes",
			Description = ::UPD.getDescription({
				Fluff = "Ring their bell, then ring it again.",
				Requirement = "Blunt Attack with Mace",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Hits to the head apply [$ $|Skill+dazed_effect] for " + ::MSU.Text.colorPositive(M.ConcussiveDazeTurns) + " [turn|Concept.Turn]. Against " + controlled + " targets, they always [stun|Skill+stunned_effect] instead.",
						"One-handed: [$ $|Skill+bash] and [$ $|Skill+knock_out] cost " + ::MSU.Text.colorPositive(M.ConcussiveControlledAPDiscount) + " [Action Point|Concept.ActionPoints] less against " + controlled + " targets, and hits against them refund " + pct(::Math.round(M.ConcussiveControlledFatigueRefund * 100)) + " of the skill\'s [Fatigue|Concept.Fatigue] cost.",
						"Two-handed: when [$ $|Skill+strike_down_skill] or [$ $|Skill+knock_over_skill] stuns a target, " + ::MSU.Text.colorPositive(1) + " random enemy adjacent to it is [Dazed|Skill+dazed_effect] for " + ::MSU.Text.colorPositive(M.ConcussiveShockwaveDazeTurns) + " [turn|Concept.Turn].",
						"Two-handed: killing an enemy in melee range applies [$ $|Skill+dazed_effect] to all enemies adjacent to it for " + ::MSU.Text.colorPositive(M.ConcussiveKillDazeTurns) + " [turn|Concept.Turn]. Does not work with the Polemace."
					]
				}]
			})
		},
		{
			ID = "perk.mastery.mace",
			Key = "SpecMace",
			Description = ::UPD.getDescription({
				Fluff = "Master maces to beat your opponents into submission, armored or not.",
				Requirement = "Mace",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Skills build up " + pct(25) + " less [Fatigue|Concept.Fatigue].",
						"Gain the [$ $|Perk+perk_rf_bear_down] perk.",
						"[$ $|Skill+knock_out], [$ $|Skill+knock_over_skill] and [$ $|Skill+strike_down_skill] have a " + pct(100) + " chance to [stun|Skill+stunned_effect] the target if not immune.",
						::NWM.ReachMastery.getTooltipLine("Mace"),
						"One-handed: after you stun a target, gain " + pos(M.MasteryGuardMeleeDefense) + " [Melee Defense|Concept.MeleeDefense] until your next [turn|Concept.Turn].",
						"Two-handed: hits always apply [$ $|Skill+dazed_effect] to the target for " + ::MSU.Text.colorPositive(M.MasteryDazeTurns) + " [turn|Concept.Turn]."
					]
				}]
			})
		},
		{
			ID = "perk.rf_bone_breaker",
			Key = "RF_BoneBreaker",
			Description = ::UPD.getDescription({
				Fluff = "Snap, crunch, crumble. Music to your ears!",
				Requirement = "Blunt Attack with Mace",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Every hit applies a stack of [Crushed|Skill+nwm_crushed_effect] for the rest of the battle. Also works against targets that cannot be stunned.",
						"One-handed: up to " + ::MSU.Text.colorPositive(M.CrushedMaxStacks1H) + " stacks of Crushed, and every hit also applies a stack of [Winded|Skill+nwm_winded_effect] (up to " + ::MSU.Text.colorPositive(M.WindedMaxStacks) + " stacks).",
						"Two-handed: up to " + ::MSU.Text.colorPositive(M.CrushedMaxStacks2H) + " stacks of Crushed, and a hit to the head applies all of them at once. Attacks against " + controlled + " targets ignore an additional " + pct(::Math.round(M.BoneBreakerArmorIgnore * 100)) + " of armor."
					]
				}]
			})
		},
		{
			// Granted by Mace Mastery; uses the Controlled list (nwm/mace/hooks/skills/perks/perk_rf_bear_down.nut)
			ID = "perk.rf_bear_down",
			Key = "RF_BearDown",
			Description = ::UPD.getDescription({
				Fluff = "\'Give their \'ead a nice knock, then move in for the kill!\'",
				Requirement = "Mace",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Against " + controlled + " targets, gain " + ::MSU.Text.colorPositive("+15%") + " chance to hit the head and " + ::MSU.Text.colorPositive("33%") + " reduced [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary]."
					]
				}]
			})
		},
		{
			// Not a mace perk: Executioner now uses the same Controlled list (nwm/hooks/skills/perks/perk_coup_de_grace.nut)
			ID = "perk.coup_de_grace",
			Key = "CoupDeGrace",
			Description = ::UPD.getDescription({
				Fluff = "\'Off with their heads!\'",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Damage is increased by " + pct(20) + " against enemies who have sustained an [injury|Concept.Injury] or are " + controlled + "."
					]
				}]
			})
		}
	];
}

::NWM.FirstWorldInit.push(function() {
	// The "Controlled" keyword: hovering it lists the effects, each of which can be hovered again
	local concepts = ::MSU.System.Tooltips.Mods[::Reforged.ID].Concept;
	concepts.NWM_Controlled <- ::MSU.Class.BasicTooltip("Controlled", ::Reforged.Mod.Tooltips.parseString(
		"Reeling, pinned or senseless, a Controlled foe can barely fight back.\n\nA character is Controlled while [Dazed|Skill+dazed_effect], [Stunned|Skill+stunned_effect], [Staggered|Skill+staggered_effect], [Rattled|Skill+rf_rattled_effect], [Netted|Skill+net_effect], [Webbed|Skill+web_effect], [Rooted|Skill+rooted_effect], [Sleeping|Skill+sleeping_effect], [Disarmed|Skill+disarmed_effect] or [Distracted|Skill+distracted_effect]."
	));

	foreach (entry in getDescriptions())
	{
		::UPD.setDescription(entry.ID, entry.Key, ::Reforged.Mod.Tooltips.parseString(entry.Description));
	}
});
