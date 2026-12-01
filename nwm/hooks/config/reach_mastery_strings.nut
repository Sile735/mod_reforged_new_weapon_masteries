// Descriptions of the Reforged masteries whose only change is the per-class 2-tile AP discount
// (nwm/reach_mastery.nut): Polearm, Axe and Spear. Reforged's text, with the discount added to the adjacency line.
// Cleaver, Hammer and Mace Mastery get the same tail in their own strings files.
local tail = function( _its )
{
	return ::NWM.ReachMastery.getTooltipTail(_its);
}

local getDescriptions = function()
{
	return [
		{
			ID = "perk.mastery.polearm",
			Key = "SpecPolearm",
			Description = ::UPD.getDescription({
				Fluff = "Master polearms and supporting your allies.",
				Requirement = "Polearm",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue].",
						"Gain the [$ $|Perk+perk_rf_bolster] perk.",
						"Polearms no longer have a penalty for attacking targets directly adjacent" + tail("their")
					]
				}]
			})
		},
		{
			ID = "perk.mastery.axe",
			Key = "SpecAxe",
			Description = ::UPD.getDescription({
				Fluff = "Master combat with axes and disable enemy armaments.",
				Requirement = "Axe",
				Effects = [
					{
						Type = ::UPD.EffectType.Passive,
						Description = [
							"Skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue].",
							"[$ $|Skill+round_swing] gains " + ::MSU.Text.colorPositive("+5%") + " chance to hit.",
							"The [$ $|Item+longaxe] and [$ $|Item+rf_poleaxe] no longer have a penalty for attacking targets directly adjacent" + tail("their")
						]
					},
					{
						Type = ::UPD.EffectType.Active,
						Description = [
							"Unlocks the [$ $|Skill+rf_bearded_blade_skill] skill which allows you to disarm your opponents during an attack or when they miss attacks against you."
						]
					},
					{
						Type = ::UPD.EffectType.Active,
						Description = [
							"Unlocks the [$ $|Skill+rf_hook_shield_skill] skill which allows you to reduce the effectiveness of your target\'s shield."
						]
					}
				]
			})
		},
		{
			ID = "perk.mastery.spear",
			Key = "SpecSpear",
			Description = ::UPD.getDescription({
				Fluff = "Master fighting with spears and keeping the enemy at bay.",
				Requirement = "Spear",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue].",
						"[$ $|Skill+spearwall] is no longer disabled once an opponent manages to overcome it. Instead, [$ $|Skill+spearwall] can still be used and continues to give free attacks on any further opponent attempting to enter the [Zone of Control|Concept.ZoneOfControl]",
						"When starting your [turn|Concept.Turn] with a spear equipped, the first piercing spear attack costs " + ::MSU.Text.colorPositive("no") + " [Action Points|Concept.ActionPoints] and builds " + ::MSU.Text.colorPositive("50%") + " less [Fatigue|Concept.Fatigue]. This expires upon moving from your position if using a two-handed spear, or moving more than 1 tile if using a one-handed spear.",
						"The [$ $|Item+spetum] and [$ $|Item+warfork] no longer have a penalty for attacking targets directly adjacent" + tail("their")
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
