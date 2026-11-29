// Dismantle's description (UPD format, like Reforged): Reforged's text unchanged, plus the Smash Shield line.
// Set at first world init, after Reforged has set and parsed its own (same as the other reworked perks).
local getDescriptions = function()
{
	local pct = ::MSU.Text.colorPositive(::Math.round((::NWM.Axe.DismantleSmashShieldMult - 1.0) * 100) + "%");
	return [
		{
			ID = "perk.rf_dismantle",
			Key = "RF_Dismantle",
			Description = ::UPD.getDescription({
				Fluff = "Strip them of their protection while they still wear it!",
				Requirement = "Cutting Attack with Axe",
				Effects = [{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Every successful hit has a chance to apply the [$ $|Skill+rf_dismantled_effect] effect, which causes the target to receive a stacking " + ::MSU.Text.colorNegative("+20%") + " damage received ignoring armor on the body part hit for the remainder of the combat.",
						"The chance is equal to the ratio of armor damage inflicted to remaining armor on the body part hit.",
						"[$ $|Skill+split_shield] with an axe deals " + pct + " more damage to shields and inflicts " + pct + " more [Fatigue|Concept.Fatigue]."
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
