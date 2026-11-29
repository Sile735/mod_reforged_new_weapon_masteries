// "Controlled": a character affected by any of these effects. The single list behind every Controlled check:
// the Mace perks, Bear Down (its own list is replaced by this one), Executioner and Deathblow (Qatal Daggers).
// Reforged's original Bear Down list plus Disarmed and Distracted.
::NWM.ControlEffects <- [
	"effects.stunned",
	"effects.dazed",
	"effects.rf_rattled",
	"effects.net",
	"effects.sleeping",
	"effects.staggered",
	"effects.rooted",
	"effects.web",
	"effects.disarmed",
	"effects.distracted"
];

::NWM.isControlled <- function( _target )
{
	local effects = ::NWM.ControlEffects;
	return _target.getSkills().getSkillsByFunction(@(_s) effects.find(_s.getID()) != null).len() != 0;
}
