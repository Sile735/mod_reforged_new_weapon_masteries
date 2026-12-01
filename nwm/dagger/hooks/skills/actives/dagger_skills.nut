// ---- Target-dependent costs (nwm/cost_target.nut) for every skill a dagger can attack with:
// Swift Stabs' AP discount against the chain target, and Between the Ribs' Puncture Fatigue reduction.
// The modifiers themselves are in nwm/dagger/dagger_helpers.nut and only apply to dagger attacks, so hooking skills
// that other weapons share (Stab on Reforged's Ancient Sword, Puncture on swords via Half-Swording) is harmless.
::NWM.CostTarget.hookSkill("scripts/skills/actives/stab");
::NWM.CostTarget.hookSkill("scripts/skills/actives/puncture");
::NWM.CostTarget.hookSkill("scripts/skills/actives/deathblow_skill");
::NWM.CostTarget.hookSkill("scripts/skills/actives/nwm_swift_stab_skill");
// The base game's Estoc (two-handed dagger): its own Stab, Perforate and Skewer are piercing dagger attacks too
::NWM.CostTarget.hookSkill("scripts/skills/actives/estoc_stab_skill");
::NWM.CostTarget.hookSkill("scripts/skills/actives/perforate_skill");
::NWM.CostTarget.hookSkill("scripts/skills/actives/skewer_skill");

// ---- Deathblow (Qatal Daggers): +33% damage and +20% damage ignoring armor against every Controlled target
// (nwm/controlled.nut). Vanilla only counted Dazed, Stunned, Sleeping, Netted, Webbed and Rooted; Staggered,
// Rattled, Disarmed and Distracted now count too.
::NWM.HooksMod.hook("scripts/skills/actives/deathblow_skill", function(q) {
	q.getTooltip = @() { function getTooltip()
	{
		local ret = this.getDefaultTooltip();
		ret.push({
			id = 8,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString("Inflicts " + ::MSU.Text.colorPositive(::Math.round((::NWM.Dagger.DeathblowDamageMult - 1.0) * 100) + "%") + " more damage and ignores an additional " + ::MSU.Text.colorPositive(::Math.round(::NWM.Dagger.DeathblowDirectDamageAdd * 100) + "%") + " of armor against [Controlled|Concept.NWM_Controlled] targets")
		});
		return ret;
	}}.getTooltip;

	q.onAnySkillUsed = @() { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (_skill != this || _targetEntity == null || !::NWM.isControlled(_targetEntity))
			return;
		_properties.DamageTotalMult *= ::NWM.Dagger.DeathblowDamageMult;
		_properties.DamageDirectAdd += ::NWM.Dagger.DeathblowDirectDamageAdd;
	}}.onAnySkillUsed;
});

// ---- Crowded (Reforged): applies to every melee attack with a range above 1, which includes Swift Stab (range 2).
// Swift Stab strikes from the tile next to its target, like a normal dagger attack, so Crowded never applies to it,
// and its tooltip no longer says it can be affected.
::NWM.HooksMod.hook("scripts/skills/special/rf_polearm_adjacency", function(q) {
	q.isEnabledForSkill = @(__original) { function isEnabledForSkill( _skill )
	{
		return _skill.getID() != "actives.nwm_swift_stab" && __original(_skill);
	}}.isEnabledForSkill;
});

// ---- Lunge (fencing swords): the dash counts as movement for Ghostlike, like Swift Stab's.
// Marked before vanilla's onTeleportDone runs its Spearwall check and the attack. If the Lunge is repelled, the
// push-back is a new movement and clears the marks again (see nwm/dagger/hooks/skills/perks/perk_rf_ghostlike.nut).
::NWM.HooksMod.hook("scripts/skills/actives/lunge_skill", function(q) {
	q.onTeleportDone = @(__original) { function onTeleportDone( _entity, _tag )
	{
		::NWM.Dagger.onDashLanded(_entity);
		__original(_entity, _tag);
	}}.onTeleportDone;

	q.getTooltip = @(__original) { function getTooltip()
	{
		local ret = __original();
		local dash = ::NWM.Dagger.getDashTooltip(this, 8);
		if (dash != null)
			ret.push(dash);
		return ret;
	}}.getTooltip;
});
