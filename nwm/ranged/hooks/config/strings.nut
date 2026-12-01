// Hybridization: the new description
local R = ::NWM.Ranged;

::NWM.FirstWorldInit.push(function() {
	local description = ::UPD.getDescription({
		Fluff = "\'Crossbow, javelin, hatchet... they all kill just the same!\'",
		Effects = [{
			Type = ::UPD.EffectType.Passive,
			Description = [
				"Gain " + ::MSU.Text.colorPositive("10%") + " of your base [Ranged Skill|Concept.RangeSkill] as additional [Melee Skill|Concept.MeleeSkill] and [Melee Defense|Concept.MeleeDefense].",
				"Throwing attacks gain " + ::MSU.Text.colorPositive(::Math.round(R.HybridThrowingMult * 100) + "%") + " of your current [Melee Skill|Concept.MeleeSkill] as additional chance to hit.",
				"Bow, crossbow and firearm attacks gain " + ::MSU.Text.colorPositive(::Math.round(R.HybridShooterMult * 100) + "%") + " of your current [Melee Skill|Concept.MeleeSkill] as additional chance to hit against targets up to " + ::MSU.Text.colorPositive(R.HybridShooterMaxDistance) + " tiles away.",
				"Can switch to or from a ranged weapon for free once per [turn|Concept.Turn]. Does not stack with other free swap skills."
			]
		}]
	});
	::UPD.setDescription("perk.rf_hybridization", "RF_Hybridization", ::Reforged.Mod.Tooltips.parseString(description));
});
