// Perk descriptions of the reworked Mace perks (UPD format, like Reforged).
// Applied at first world init, after Reforged has set and parsed its own descriptions (this mod loads after Reforged).
local M = ::NWM.Mace;
local pct = @(_v) ::MSU.Text.colorPositive(_v + "%");
local pos = @(_v) ::MSU.Text.colorPositive("+" + _v);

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
					"One-handed: after your hit leaves a target [Dazed|Skill+dazed_effect] or [Staggered|Skill+staggered_effect], your next [$ $|Skill+knock_out] against it refunds " + ::MSU.Text.colorPositive(M.ConcussivePrimedAPRefund) + " [Action Point|Concept.ActionPoints] and has " + pct("+" + M.ConcussivePrimedStunBonus) + " chance to stun.",
					"Two-handed: when [$ $|Skill+strike_down_skill] or [$ $|Skill+knock_over_skill] stuns a target, all enemies adjacent to it are [Dazed|Skill+dazed_effect] for " + ::MSU.Text.colorPositive(M.ConcussiveShockwaveDazeTurns) + " [turn|Concept.Turn]."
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
					"[$ $|Skill+knock_out], [$ $|Skill+knock_over_skill] and [$ $|Skill+strike_down_skill] have a " + pct(75 + M.MasteryStunBonus) + " chance to [stun|Skill+stunned_effect] the target (instead of " + pct(75) + ").",
					"The Polemace no longer has a penalty for attacking targets directly adjacent.",
					"One-handed: after you stun a target, gain " + pos(M.MasteryGuardMeleeDefense) + " [Melee Defense|Concept.MeleeDefense] until your next [turn|Concept.Turn].",
					"Two-handed: attacks against [Dazed|Skill+dazed_effect], [Stunned|Skill+stunned_effect], [Staggered|Skill+staggered_effect], netted, webbed, rooted, sleeping or [Rattled|Skill+rf_rattled_effect] targets ignore an additional " + pct(M.MasteryArmorIgnore * 100) + " of armor.",
					"From 2 tiles away: [$ $|Skill+knock_over_skill] has " + pct("+" + M.MasteryReachStunBonus) + " chance to stun."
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
					"One-handed: up to " + ::MSU.Text.colorPositive(M.CrushedMaxStacks1H) + " stacks, and each stack also lowers the target's [Fatigue|Concept.Fatigue] recovery by " + ::MSU.Text.colorPositive(3) + ".",
					"Two-handed: up to " + ::MSU.Text.colorPositive(M.CrushedMaxStacks2H) + " stacks. Hits against [Dazed|Skill+dazed_effect], [Stunned|Skill+stunned_effect], [Staggered|Skill+staggered_effect], netted, webbed, rooted, sleeping or [Rattled|Skill+rf_rattled_effect] targets always inflict an [injury|Concept.InjuryTemporary] (once per target per turn). Deal " + pct(::Math.round((M.BoneBreakerStunImmuneDamageMult - 1) * 100)) + " more damage against targets that cannot be stunned.",
					"From 2 tiles away: each hit applies " + ::MSU.Text.colorPositive(M.CrushedReachExtraStacks) + " additional stack."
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
