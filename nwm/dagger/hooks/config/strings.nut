// Perk descriptions of the reworked Dagger perks (UPD format, like Reforged), set at first world init after Reforged
// has set and parsed its own (same as the Mace and Hammer perks).
//
// "Northern Daggers" is a new keyword, added as a nested-tooltip concept of Reforged
// ([Northern Daggers|Concept.NWM_NorthernDaggers]), so players can hover it to see which daggers get Swift Stab.
local D = ::NWM.Dagger;
local num = @(_v) ::MSU.Text.colorPositive(_v);
local allyNext = "for each ally also next to the target";

local getDescriptions = function()
{
	return [
		{
			// Reforged's line, unchanged, plus the Puncture rider
			ID = "perk.rf_between_the_ribs",
			Key = "RF_BetweenTheRibs",
			Description = ::UPD.getDescription({
				Fluff = "When friends hold them fast, a blade finds the gap.",
				Requirement = "Piercing Attack with Dagger",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Attacks against [surrounded|Concept.Surrounding] targets deal " + ::MSU.Text.colorPositive("10%") + " more damage and have " + ::MSU.Text.colorPositive("+10%") + " armor penetration " + allyNext + ".",
						"[$ $|Skill+puncture] costs " + num(D.RibsPunctureFatiguePerAlly) + " less [Fatigue|Concept.Fatigue] " + allyNext + ", down to a minimum of " + num(D.RibsPunctureFatigueMin) + "."
					]
				}]
			})
		},
		{
			ID = "perk.mastery.dagger",
			Key = "SpecDagger",
			Description = ::UPD.getDescription({
				Fluff = "Master swift and deadly daggers.",
				Requirement = "Dagger",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue].",
						"[$ $|Skill+stab], [$ $|Skill+puncture], [$ $|Skill+deathblow_skill], [$ $|Skill+perforate_skill] and [$ $|Skill+skewer_skill] cost " + num(1) + " less [Action Point|Concept.ActionPoints].",
						"Ignore all [Reach Advantage|Concept.ReachAdvantage] when attacking.",
						"[$ $|Skill+stab] and [$ $|Skill+nwm_swift_stab_skill] are more effective against armor the faster you are than your target: " + num("+1%") + " armor penetration and damage to armor for every " + num(D.MasteryInitiativePerPct) + " points of [Initiative|Concept.Initiative] you have over it."
					]
				}]
			})
		},
		{
			ID = "perk.rf_swift_stabs",
			Key = "RF_SwiftStabs",
			Description = ::UPD.getDescription({
				Fluff = "Create an opening, then finish them!",
				Requirement = "Dagger",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"After you hit an enemy with any weapon, your dagger attacks against it cost " + num(D.SwiftStabsAPDiscount) + " less [Action Point|Concept.ActionPoints] for the rest of this [turn|Concept.Turn], to a minimum of " + num(D.SwiftStabsAPMin) + ".",
						"Lost when the target dies, or when you attack another target, put away your dagger, use any other skill or [wait|Concept.Wait].",
						"[Northern Daggers|Concept.NWM_NorthernDaggers] gain the [$ $|Skill+nwm_swift_stab_skill] skill."
					]
				}]
			})
		}
	];
}

::NWM.FirstWorldInit.push(function() {
	local concepts = ::MSU.System.Tooltips.Mods[::Reforged.ID].Concept;
	concepts.NWM_NorthernDaggers <- ::MSU.Class.BasicTooltip("Northern Daggers", ::Reforged.Mod.Tooltips.parseString(
		"Plain steel of the northern smiths, made for quick hands.\n\nThe Knife, Dagger, Rondel Dagger, Estoc, and their named and legendary kin. Qatal Daggers and blades that are part sword do not count."
	));

	foreach (entry in getDescriptions())
	{
		::UPD.setDescription(entry.ID, entry.Key, ::Reforged.Mod.Tooltips.parseString(entry.Description));
	}
});
