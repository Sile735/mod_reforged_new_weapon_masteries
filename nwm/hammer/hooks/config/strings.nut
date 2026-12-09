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
						"Each attack that hits, including attacks of opportunity and [$ $|Perk+perk_rf_rebuke] counterattacks, grants a stack of [Steadfast|Skill+nwm_steadfast_effect] (" + pct(H.SteadfastDamageTakenPerStack) + " less damage taken per stack, up to " + ::MSU.Text.colorPositive(H.SteadfastMaxStacks) + " stacks, lasting " + ::MSU.Text.colorPositive(H.SteadfastDurationTurns) + " [turns|Concept.Turn], renewed whenever you gain stacks).",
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
							"[$ $|Skill+demolish_armor_skill] costs " + ::MSU.Text.colorPositive(H.MasteryDemolishAPDiscount) + " [Action Point|Concept.ActionPoints] less. Does not stack with the Polehammer's discount.",
							"The [$ $|Item+polehammer] no longer has a penalty for attacking targets directly adjacent" + ::NWM.ReachMastery.getTooltipTail("its"),
							"[$ $|Skill+shatter_skill] has " + ::MSU.Text.colorPositive("+5%") + " chance to hit.",
							"Two-handed: [$ $|Skill+staggered_effect] lasts " + ::MSU.Text.colorPositive(H.MasteryStaggerExtraTurns) + " extra [turn|Concept.Turn]."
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
				Fluff = "Every plate you crack is a debt. Collect it in one blow.",
				Requirement = "Hammer",
				Effects = [
					{
						Type = ::UPD.EffectType.Passive,
						Description = [
							"Every " + ::MSU.Text.colorPositive(H.FullForceArmorDamagePerCharge) + " armor damage you deal with hammers grants a charge of Full Force, also with attacks of opportunity and [$ $|Perk+perk_rf_rebuke] counterattacks. Charges stack and last until the end of the battle."
						]
					},
					{
						Type = ::UPD.EffectType.Active,
						Description = [
							"Unlock [$ $|Skill+nwm_full_force_skill]: a strike for " + ::MSU.Text.colorNegative(1) + " [Action Point|Concept.ActionPoints] and " + ::MSU.Text.colorNegative(25) + " [Fatigue|Concept.Fatigue] that spends all your remaining [Action Points|Concept.ActionPoints]. Deals " + ::MSU.Text.colorPositive("+" + H.FullForceFlatDamage) + " damage, and " + pct(H.FullForceDamagePerExtraAP) + " more for each extra [Action Point|Concept.ActionPoints] spent. Always [staggers|Skill+staggered_effect] on a hit; if the target\'s shield stops it, it still staggers and knocks them back. Uses one charge."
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
