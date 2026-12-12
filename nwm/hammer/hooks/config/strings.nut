// Perk names and descriptions of the reworked Hammer perks (UPD format, like Reforged).
//
// Deep Impact becomes Ironbreaker. The name is changed right away (this file runs in the Late bucket, before any
// perk is created - perk_rf_deep_impact reads it in create()), in both places Reforged uses it: the string table
// and the perk definition that the perk tree shows. Descriptions are set at first world init, after Reforged has
// set and parsed its own (same as the Mace perks, nwm/mace/hooks/config/strings.nut).
local H = ::NWM.Hammer;
local pct = @(_v) ::MSU.Text.colorPositive(::Math.round(_v * 100) + "%");

::Const.Strings.PerkName.RF_DeepImpact = "Ironbreaker";
local deepImpactDef = ::Const.Perks.findById("perk.rf_deep_impact");
if (deepImpactDef != null)
	deepImpactDef.Name = ::Const.Strings.PerkName.RF_DeepImpact;

local getDescriptions = function()
{
	return [
		{
			ID = "perk.rf_rattle",
			Key = "RF_Rattle",
			Description = ::UPD.getDescription({
				Fluff = "Every blow rings through their bones - and plants your feet deeper.",
				Requirement = "Blunt Attack with Hammer",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Every hit applies the [$ $|Skill+rf_rattled_effect] effect until the end of the target\'s next [turn|Concept.Turn]. Stacks up to " + ::MSU.Text.colorPositive(H.RattledMaxStacks) + " times.",
						"Each attack that hits grants a stack of [Steadfast|Skill+nwm_steadfast_effect] (" + pct(H.SteadfastDamageTakenPerStack) + " less damage taken per stack, up to " + ::MSU.Text.colorPositive(H.SteadfastMaxStacks) + " stacks, each lasting " + ::MSU.Text.colorPositive(H.SteadfastDurationTurns) + " [turns|Concept.Turn]).",
						"[$ $|Skill+crush_armor] and [$ $|Skill+demolish_armor_skill] grant " + ::MSU.Text.colorPositive(H.SteadfastStacksArmorSkills) + " stacks of Steadfast instead of 1."
					]
				}]
			})
		},
		{
			ID = "perk.mastery.hammer",
			Key = "SpecHammer",
			Description = ::UPD.getDescription({
				Fluff = "Master hammers and fighting against heavily armored opponents.",
				Requirement = "Hammer",
				Effects = [
					{
						Type = ::UPD.EffectType.Passive,
						Description = [
							"Skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue].",
							"[$ $|Skill+crush_armor] and [$ $|Skill+demolish_armor_skill] inflict " + ::MSU.Text.colorPositive("33%") + " more damage against armor and apply the [$ $|Skill+rf_dented_armor_effect] effect.",
							"The [$ $|Item+polehammer] no longer has a penalty for attacking targets directly adjacent. Hammer skills that reach " + ::MSU.Text.colorPositive(2) + " tiles and cost " + ::NWM.ReachMastery.MinBaseAPCost + " [Action Points|Concept.ActionPoints] cost " + ::MSU.Text.colorPositive(::NWM.ReachMastery.MinBaseAPCost - ::NWM.ReachMastery.APDiscount) + " instead.",
							"[$ $|Skill+shatter_skill] has " + ::MSU.Text.colorPositive("+5%") + " chance to hit."
						]
					},
					{
						Type = ::UPD.EffectType.Active,
						Description = [
							"When using two-handed hammers gain the [$ $|Skill+rf_pummel_skill] skill."
						]
					}
				]
			})
		},
		{
			ID = "perk.rf_deep_impact",
			Key = "RF_DeepImpact",
			Description = ::UPD.getDescription({
				Fluff = "Every plate you crack leaves an opening. Take it.",
				Requirement = "Hammer",
				Effects = [
					{
						Type = ::UPD.EffectType.Passive,
						Description = [
							"Every " + ::MSU.Text.colorPositive(H.FollowThroughArmorDamagePerCharge) + " armor damage you deal with hammers grants a charge of Follow Through (its own hits don't count). Charges stack and last until the end of the battle."
						]
					},
					{
						Type = ::UPD.EffectType.Active,
						Description = [
							"Unlock [$ $|Skill+nwm_follow_through_skill]: the hammer's main attack (Hammer, Smite, Batter or Sunder) with the same damage and effects, for " + ::MSU.Text.colorNegative(H.FollowThroughAPCostOneHanded) + " [Action Point|Concept.ActionPoints] with one-handed hammers or " + ::MSU.Text.colorNegative(H.FollowThroughAPCostTwoHanded) + " with two-handed ones, and " + ::MSU.Text.colorNegative(H.FollowThroughFatigueCost) + " [Fatigue|Concept.Fatigue]. If the target\'s shield stops it, it still [staggers|Skill+staggered_effect] and knocks them back. Uses one charge."
						]
					}
				]
			})
		}
	];
}

::NWM.FirstWorldInit.push(function() {
	foreach (entry in getDescriptions())
	{
		::UPD.setDescription(entry.ID, entry.Key, ::Reforged.Mod.Tooltips.parseString(entry.Description));
	}
});
