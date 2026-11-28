// "Controlled": a character affected by any of these effects. Used by the reworked Mace perks and by Executioner.
// Reforged's Bear Down list plus Disarmed and Distracted (Bear Down itself is left unchanged).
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
