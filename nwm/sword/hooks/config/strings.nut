// Descriptions of Sword Mastery, Fencer and the Passing Step perk (UPD format, like Reforged), set at first world init
// after Reforged has set and parsed its own (same as the other reworked groups).
local getDescriptions = function()
{
	return [
		{
			// Reforged's text, Passing Step's requirement changed and the Fencer line added
			ID = "perk.mastery.sword",
			Key = "SpecSword",
			Description = ::UPD.getDescription({
				Fluff = "Master the art of swordfighting and using your opponent\'s mistakes to your advantage.",
				Requirement = "Sword",
				Effects = [
					{
						Type = ::UPD.EffectType.Passive,
						Description = [
							"Skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue].",
							"[$ $|Skill+riposte] no longer has a penalty to hitchance.",
							"[$ $|Skill+gash_skill] has a " + ::MSU.Text.colorNegative("50%") + " lower [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary].",
							"[$ $|Skill+split] and [$ $|Skill+swing] no longer have a penalty to hitchance and gain " + ::MSU.Text.colorPositive("+5%") + " chance to hit.",
							"While wielding a fencing sword, gain the [$ $|Perk+perk_rf_fencer] perk."
						]
					},
					{
						Type = ::UPD.EffectType.Active,
						Description = [
							"Unlocks the [$ $|Skill+rf_passing_step_skill] skill which, immediately after a successful attack, allows you to move one tile ignoring [Zone of Control|Concept.ZoneOfControl] with reduced [Action Point|Concept.ActionPoints] cost but " + ::MSU.Text.colorNegative("+2") + " [Fatigue|Concept.Fatigue] cost.",
							"The target tile for the movement must be adjacent to an enemy.",
							"Requires a successful attack against an adjacent enemy, using a two-handed or double-gripped sword."
						]
					}
				]
			})
		},
		{
			ID = "perk.rf_fencer",
			Key = "RF_Fencer",
			Description = ::UPD.getDescription({
				Fluff = "Master the art of fighting with a nimble sword.",
				Requirement = "Fencing Sword",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"When using a one-handed fencing sword, the [Action Point|Concept.ActionPoints] costs of [$ $|Skill+rf_sword_thrust_skill], [$ $|Skill+riposte] and [$ $|Skill+lunge_skill] are reduced by " + ::MSU.Text.colorPositive(1) + ".",
						"When using a two-handed fencing sword, the range of [$ $|Skill+lunge_skill] is increased by " + ::MSU.Text.colorPositive(1) + " tile."
					]
				}],
				Footer = ::MSU.Text.colorNegative("Cannot be picked. Granted by Sword Mastery while wielding a fencing sword.")
			})
		},
		{
			ID = "perk.rf_passing_step",
			Key = "RF_PassingStep",
			Description = ::UPD.getDescription({
				Fluff = "Practiced footwork allows you to dance around your opponents!",
				Requirement = "Sword",
				Effects = [{
					Type = ::UPD.EffectType.Active,
					Description = [
						"Unlocks the [$ $|Skill+rf_passing_step_skill] skill which, immediately after a successful attack against an adjacent enemy, allows you to move one tile ignoring [Zone of Control|Concept.ZoneOfControl] with reduced [Action Point|Concept.ActionPoints] cost and [Fatigue|Concept.Fatigue] cost of movement.",
						"The target tile for the movement must be adjacent to an enemy.",
						"Only works with Two-Handed swords or with One-Handed swords with the offhand free."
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
