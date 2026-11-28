// Executioner (perk_coup_de_grace): +20% damage against targets that are injured or Controlled.
// Reforged's version: injured, sleeping, stunned, netted, webbed or rooted. Now uses the full Controlled list
// (::NWM.ControlEffects), so Dazed, Staggered, Rattled, Disarmed and Distracted count as well.
::NWM.HooksMod.hook("scripts/skills/perks/perk_coup_de_grace", function(q) {
	q.m.NWM_DamageMult <- 1.2;

	q.nwm_isValidTarget <- function( _skill, _targetEntity )
	{
		return _targetEntity != null && _skill.isAttack()
			&& (_targetEntity.getSkills().hasSkillOfType(::Const.SkillType.TemporaryInjury) || ::NWM.isControlled(_targetEntity));
	}

	q.onAnySkillUsed = @() { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (this.nwm_isValidTarget(_skill, _targetEntity))
			_properties.DamageTotalMult *= this.m.NWM_DamageMult;
	}}.onAnySkillUsed;

	q.onBeforeTargetHit = @() { function onBeforeTargetHit( _skill, _targetEntity, _hitInfo )
	{
		if (this.nwm_isValidTarget(_skill, _targetEntity))
			this.spawnIcon("perk_16", this.getContainer().getActor().getTile());
	}}.onBeforeTargetHit;
});
