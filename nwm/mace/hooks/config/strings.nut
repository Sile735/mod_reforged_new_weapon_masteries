// Perk descriptions of the reworked Mace perks (UPD format, like Reforged).
// Applied at first world init, after Reforged has set and parsed its own descriptions (this mod loads after Reforged).
local M = ::NWM.Mace;
local pct = @(_v) ::MSU.Text.colorPositive(_v + "%");
local pos = @(_v) ::MSU.Text.colorPositive("+" + _v);
local controlledList = "[Dazed|Skill+dazed_effect], [Stunned|Skill+stunned_effect], [Staggered|Skill+staggered_effect], [Rattled|Skill+rf_rattled_effect], netted, webbed, rooted or sleeping";

local descriptions = [
	{
		ID = "perk.rf_concussive_strikes",
		Key = "RF_ConcussiveStrikes",
		Description = ::UPD.getDescription({
			Fluff = "Ring their bell, then ring it again.",
			Requirement = "Blunt Attack with Mace",
			Effects = [{
				Type = ::UPD.EffectType.Passive,
				Description = [
					"Hits to the head apply [$ $|Skill+dazed_effect] for " + ::MSU.Text.colorPositive(M.ConcussiveDazeTurns) + " [turn|Concept.Turn].",
					"One-handed: [$ $|Skill+bash] and [$ $|Skill+knock_out] cost " + ::MSU.Text.colorPositive(M.ConcussiveControlledAPDiscount) + " [Action Point|Concept.ActionPoints] less against " + controlledList + " targets, and hits against them refund " + pct(::Math.round(M.ConcussiveControlledFatigueRefund * 100)) + " of the skill\'s [Fatigue|Concept.Fatigue] cost.",
					"Two-handed: when [$ $|Skill+strike_down_skill] or [$ $|Skill+knock_over_skill] stuns a target, " + ::MSU.Text.colorPositive(1) + " random enemy adjacent to it is [Dazed|Skill+dazed_effect] for " + ::MSU.Text.colorPositive(M.ConcussiveShockwaveDazeTurns) + " [turn|Concept.Turn]."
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
					"The Polemace no longer has a penalty for attacking targets directly adjacent.",
					"One-handed: after you stun a target, gain " + pos(M.MasteryGuardMeleeDefense) + " [Melee Defense|Concept.MeleeDefense] until your next [turn|Concept.Turn].",
					"Two-handed: attacks against " + controlledList + " targets ignore an additional " + pct(::Math.round(M.MasteryArmorIgnore * 100)) + " of armor."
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
					"Every hit applies a stack of [Crushed|Skill+nwm_crushed_effect] for the rest of the battle: " + ::MSU.Text.colorNegative("-5") + " [Melee Defense|Concept.MeleeDefense] and " + ::MSU.Text.colorNegative("-5") + " [Initiative|Concept.Initiative] per stack. Also works against targets that cannot be stunned.",
					"One-handed: up to " + ::MSU.Text.colorPositive(M.CrushedMaxStacks1H) + " stacks of Crushed, and every hit also applies a stack of [Winded|Skill+nwm_winded_effect] (" + ::MSU.Text.colorNegative("-3") + " [Fatigue Recovery|Concept.FatigueRecovery] per stack, up to " + ::MSU.Text.colorPositive(M.WindedMaxStacks) + " stacks).",
					"Two-handed: up to " + ::MSU.Text.colorPositive(M.CrushedMaxStacks2H) + " stacks of Crushed. Hits against " + controlledList + " targets always inflict an [injury|Concept.InjuryTemporary] (once per target per turn). Deal " + pct(::Math.round((M.BoneBreakerStunImmuneDamageMult - 1) * 100)) + " more damage against targets that cannot be stunned."
				]
			}]
		})
	}
];

::NWM.FirstWorldInit.push(function() {
	foreach (entry in descriptions)
	{
		::UPD.setDescription(entry.ID, entry.Key, ::Reforged.Mod.Tooltips.parseString(entry.Description));
	}
});
