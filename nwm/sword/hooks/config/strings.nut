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
				Effects = [
					{
						Type = ::UPD.EffectType.Passive,
						Description = [
							"[$ $|Skill+skewer_skill], [$ $|Skill+perforate_skill] and the fencing sword\'s other skills build up " + ::MSU.Text.colorPositive("20%") + " less [Fatigue|Concept.Fatigue], like its [$ $|Skill+rf_sword_thrust_skill], [$ $|Skill+lunge_skill] and [$ $|Skill+riposte].",
							"[$ $|Skill+skewer_skill] gains " + ::MSU.Text.colorPositive("+10%") + " chance to hit, like [$ $|Skill+rf_sword_thrust_skill] and [$ $|Skill+lunge_skill]."
						]
					},
					{
						Type = ::UPD.EffectType.Active,
						Description = [
							"Gain the [$ $|Skill+perforate_skill] skill."
						]
					}
				],
				Footer = ::MSU.Text.colorNegative("Cannot be picked. Granted by Sword Mastery while wielding a fencing sword.")
			})
		},
		{
			// Reforged's text plus the Strike First rider
			ID = "perk.rf_tempo",
			Key = "RF_Tempo",
			Description = ::UPD.getDescription({
				Fluff = "By keeping ahead of your opponent, you set the terms of engagement!",
				Requirement = "Sword",
				Effects = [
					{
						Type = ::UPD.EffectType.Passive,
						Description = [
							"Gain " + ::MSU.Text.colorPositive(1) + " stack for every hit or miss against any target during your [turn|Concept.Turn].",
							"Each stack increases your [Initiative|Concept.Initiative] by " + ::MSU.Text.colorPositive("+15") + ". This bonus is carried over into your next [turn|Concept.Turn] but only until the first skill used or upon [waiting|Concept.Wait] that [turn|Concept.Turn].",
							"During a [turn|Concept.Turn] gain " + ::MSU.Text.colorPositive("half") + " of the stacks gained during the previous [turn|Concept.Turn] as additional [Action Points|Concept.ActionPoints] and attacks build up " + ::MSU.Text.colorPositive("5%") + " less [Fatigue|Concept.Fatigue] per such stack.",
							"While [$ $|Skill+riposte_effect] is active, you may strike first when an adjacent enemy attacks you in melee. The chance is your [Initiative|Concept.Initiative] " + ::MSU.Text.colorPositive("+" + ::NWM.Sword.StrikeFirstBonus) + " minus the attacker\'s, up to " + ::MSU.Text.colorPositive(::NWM.Sword.StrikeFirstMaxChance + "%") + "."
						]
					}
				]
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
