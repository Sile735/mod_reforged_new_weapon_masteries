// Perk names and descriptions of the reworked Hammer perks (UPD format, like Reforged).
//
// Deep Impact becomes Ironbreaker. The name is changed right away (this file runs in the Late bucket, before any
// perk is created - perk_rf_deep_impact reads it in create()), in both places Reforged uses it: the string table
// and the perk definition that the perk tree shows. Descriptions are set at first world init, after Reforged has
// set and parsed its own (same as the Mace perks, nwm/mace/hooks/config/strings.nut).
//
// "Full Armor Break" is a new keyword, added as a nested-tooltip concept of Reforged like "Controlled"
// ([Full Armor Break|Concept.NWM_FullArmorBreak]), so players can hover it to see exactly what counts.
local H = ::NWM.Hammer;
local pct = @(_v) ::MSU.Text.colorPositive(::Math.round(_v * 100) + "%");

::Const.Strings.PerkName.RF_DeepImpact = "Ironbreaker";
local deepImpactDef = ::Const.Perks.findById("perk.rf_deep_impact");
if (deepImpactDef != null)
	deepImpactDef.Name = ::Const.Strings.PerkName.RF_DeepImpact;

local getDescriptions = function()
{
	// Hoverable keyword plus a short reminder of the rule, so the perk text is readable without hovering
	local fullBreak = "[Full Armor Break|Concept.NWM_FullArmorBreak] (head or body armor with " + ::MSU.Text.colorPositive(H.ArmorBreakMinDurability + "+") + " maximum durability reduced to " + ::MSU.Text.colorNegative(0) + ")";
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
						"Each attack that hits, including attacks of opportunity and [$ $|Perk+perk_rf_rebuke] counterattacks, grants a stack of [Steadfast|Skill+nwm_steadfast_effect] (" + pct(H.SteadfastDamageTakenPerStack) + " less damage taken per stack, up to " + ::MSU.Text.colorPositive(H.SteadfastMaxStacks) + " stacks, until your next [turn|Concept.Turn]).",
						"A " + fullBreak + " with [$ $|Skill+crush_armor] or [$ $|Skill+demolish_armor_skill] grants " + ::MSU.Text.colorPositive(H.SteadfastStacksOnBreak) + " stacks of Steadfast instead of 1."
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
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue].",
						"[$ $|Skill+crush_armor] and [$ $|Skill+demolish_armor_skill] inflict " + ::MSU.Text.colorPositive("33%") + " more damage against armor and apply the [$ $|Skill+rf_dented_armor_effect] effect.",
						"[$ $|Skill+demolish_armor_skill] costs " + ::MSU.Text.colorPositive(H.MasteryDemolishAPDiscount) + " [Action Point|Concept.ActionPoints] less.",
						"The [$ $|Item+polehammer] no longer has a penalty for attacking targets directly adjacent."
					]
				}]
			})
		},
		{
			ID = "perk.rf_deep_impact",
			Key = "RF_DeepImpact",
			Description = ::UPD.getDescription({
				Fluff = "Crack the shell, and the rest comes easy.",
				Requirement = "Blunt Attack with Hammer",
				Effects = [
					{
						Type = ::UPD.EffectType.Passive,
						Description = [
							"After a " + fullBreak + ", your next [$ $|Skill+hammer] (not the Polehammer\'s), [$ $|Skill+crush_armor], [$ $|Skill+demolish_armor_skill], [$ $|Skill+shatter_skill], [$ $|Skill+rf_pummel_skill] or [$ $|Skill+split_shield] costs " + ::MSU.Text.colorPositive(H.IronbreakerAPDiscount) + " [Action Points|Concept.ActionPoints] less, deals " + ::MSU.Text.colorNegative(::Math.round(H.IronbreakerDamageMult * 100) + "%") + " damage and builds " + pct(H.IronbreakerFatigueMult) + " [Fatigue|Concept.Fatigue]. Once per [turn|Concept.Turn].",
							"Also triggers on attacks of opportunity and [$ $|Perk+perk_rf_rebuke] counterattacks during the enemies\' turns: the discount then waits for your next [turn|Concept.Turn]. An unused discount is lost at the end of your [turn|Concept.Turn].",
							"Two-handed: [$ $|Skill+shatter_skill] gains " + ::MSU.Text.colorPositive("+" + H.ShatterHitChanceBonus + "%") + " chance to hit."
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
		}
	];
}

::NWM.FirstWorldInit.push(function() {
	// The "Full Armor Break" keyword. Registered before the descriptions are parsed, which link to it.
	local concepts = ::MSU.System.Tooltips.Mods[::Reforged.ID].Concept;
	concepts.NWM_FullArmorBreak <- ::MSU.Class.BasicTooltip("Full Armor Break", ::Reforged.Mod.Tooltips.parseString(
		"A Full Armor Break happens when a hammer hit reduces a head or body armor piece to " + ::MSU.Text.colorNegative("0") + " durability, and that piece has at least " + ::MSU.Text.colorPositive(H.ArmorBreakMinDurability) + " maximum durability.\n\n"
		+ "Lighter pieces (below " + ::MSU.Text.colorPositive(H.ArmorBreakMinDurability) + " maximum durability) and pieces that were already at " + ::MSU.Text.colorNegative("0") + " do not count. The maximum durability is the piece\'s full value, not what is left of it.\n\n"
		+ "Every hammer hit counts, also attacks of opportunity and [$ $|Perk+perk_rf_rebuke] counterattacks. A ringing sound plays when it happens. Used by [$ $|Perk+perk_rf_rattle] and [$ $|Perk+perk_rf_deep_impact]."
	));

	foreach (entry in getDescriptions())
	{
		::UPD.setDescription(entry.ID, entry.Key, ::Reforged.Mod.Tooltips.parseString(entry.Description));
	}
});
