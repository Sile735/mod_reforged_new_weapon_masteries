// Descriptions of the masteries that are Reforged's except for the reach weapon changes: Polearm, Axe, Spear and Flail.
// Reforged's text without the "no penalty against adjacent targets" line (nwm/hooks/skills/reach_weapon_penalty.nut),
// plus the per-class 2-tile AP discount (nwm/reach_mastery.nut).
// Cleaver, Hammer and Mace Mastery have their own strings files.
local discount = function( _class )
{
	return ::NWM.ReachMastery.getTooltipLine(_class);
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
						discount("Polearm")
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
							discount("Axe")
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
						"[$ $|Skill+spearwall] attacks with two-handed spears have no penalty against targets directly adjacent.",
						discount("Spear")
					]
				}]
			})
		},
		{
			ID = "perk.mastery.flail",
			Key = "SpecFlail",
			Description = ::UPD.getDescription({
				Fluff = "Master flails and circumvent your opponent\'s shield.",
				Requirement = "Flail",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue].",
						"[$ $|Skill+lash_skill] and [$ $|Skill+hail_skill] ignore the defense bonus granted by shields but not by [$ $|Skill+shieldwall_effect].",
						"Gain the [$ $|Perk+perk_rf_from_all_sides] perk.",
						"[$ $|Skill+pound] ignores an additional " + ::MSU.Text.colorPositive("+10%") + " of armor on head hits.",
						"[$ $|Skill+thresh] gains " + ::MSU.Text.colorPositive("+5%") + " chance to hit.",
						discount("Flail")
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
