// Perk descriptions of the reworked Cleaver perks (UPD format, like Reforged). Set at first world init, after Reforged
// has set and parsed its own (same as the Mace and Hammer perks).
local C = ::NWM.Cleaver;

// "[Severed Collarbone], [Open Neck Wound] or [...]", built from ::NWM.Cleaver.MaulerInjuries so new injuries show up
local getInjuryList = function()
{
	local links = [];
	foreach (inj in C.MaulerInjuries)
	{
		local className = inj.Script.slice(inj.Script.find("injury/") + 7);
		links.push("[$ $|Skill+" + className + "]");
	}
	local ret = links[0];
	for (local i = 1; i < links.len(); i++)
		ret += (i == links.len() - 1 ? " or " : ", ") + links[i];
	return ret;
}

local getDescriptions = function()
{
	// "6, 9 or 12"
	local t = C.MaulerInjuryThresholds;
	local steps = ::MSU.Text.colorNegative(t[0]);
	for (local i = 1; i < t.len(); i++)
		steps += (i == t.len() - 1 ? " or " : ", ") + ::MSU.Text.colorNegative(t[i]);

	return [
		{
			ID = "perk.mastery.cleaver",
			Key = "SpecCleaver",
			Description = ::UPD.getDescription({
				Fluff = "Master cleavers and fight with a bloodlust.",
				Requirement = "Cleaver",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue].",
						"Gain the [$ $|Perk+perk_rf_bloodlust] perk.",
						"[$ $|Skill+disarm_skill] only has half the penalty to hit.",
						"[$ $|Skill+rf_gouge_skill] has a " + ::MSU.Text.colorNegative("50%") + " lower [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary].",
						"The [$ $|Item+rf_voulge] no longer has a penalty for attacking targets directly adjacent" + ::NWM.ReachMastery.getTooltipTail("its")
					]
				}]
			})
		},
		{
			ID = "perk.rf_mauler",
			Key = "RF_Mauler",
			Description = ::UPD.getDescription({
				Fluff = "Flesh is the canvas on which you paint!",
				Requirement = "Cutting Attack with Cleaver",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Attacks from cleavers apply " + ::MSU.Text.colorNegative(C.MaulerBleedStacks) + " additional stacks of [$ $|Skill+bleeding_effect] on the target.",
						"Hack the wounds open: when your cleaver hit leaves the target at " + steps + " or more stacks of [$ $|Skill+bleeding_effect], it suffers a gruesome [injury|Concept.InjuryTemporary] it does not have yet, at random: " + getInjuryList() + ". These [injuries|Concept.InjuryTemporary] can only be inflicted by Mauler."
					]
				},
				{
					Type = ::UPD.EffectType.Active,
					Description = [
						"Whips gain [$ $|Skill+nwm_flog_skill]: lash one of your brothers for " + ::MSU.Text.colorDamage(C.FlogDamageMin) + " - " + ::MSU.Text.colorDamage(C.FlogDamageMax) + " damage that ignores armor and " + ::MSU.Text.colorNegative(C.FlogBleedStacks) + " stacks of [$ $|Skill+bleeding_effect], and give them a [morale check|Concept.Morale] to rise to Steady with " + ::MSU.Text.colorPositive(::Math.round(C.FlogMoraleResolveMult * 100) + "%") + " of your [Resolve|Concept.Bravery] as a bonus."
					]
				}]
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
