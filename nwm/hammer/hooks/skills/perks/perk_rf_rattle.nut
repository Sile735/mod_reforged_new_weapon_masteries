// T3 Rattle (Reforged: hammer hits apply Rattled - kept, Rattled now stacks, see effects/rf_rattled_effect.nut)
// Added: each hammer attack that hits grants a stack of Steadfast (-5% damage taken, up to 4 stacks, until your
// next turn). When Destroy Armor or Demolish Armor fully breaks a heavy armor piece (::NWM.Hammer.isArmorBreak),
// that attack grants 2 stacks instead of 1.
//
// Stacks are counted per attack, not per target: Shatter hitting three enemies grants 1 stack. The hits of an
// attack are collected in onTargetHit and turned into stacks once the attack is over (onAnySkillExecuted).
// Every hammer attack counts, also during the enemies' turns: attacks of opportunity and Rebuke's counterattacks
// are free uses of the attack skill (skill.useForFree -> use), so MSU calls onAnySkillExecuted for them as well.
// Stacks gained during an enemy turn protect for the rest of it and expire at the start of your next turn.
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_rattle", function(q) {
	q.m.NWM_HasHitThisAttack <- false;
	q.m.NWM_HasBrokenArmorThisAttack <- false;

	q.onTargetHit = @(__original) { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		__original(_skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor);
		if (!::NWM.Hammer.isHammerAttack(_skill))
			return;

		this.m.NWM_HasHitThisAttack = true;
		if (!::NWM.Hammer.isArmorBreak(_targetEntity, _bodyPart, _damageInflictedArmor))
			return;

		if (::NWM.Hammer.ArmorSkills.find(_skill.getID()) != null)
			this.m.NWM_HasBrokenArmorThisAttack = true;

		// Ironbreaker plays the break sound itself, so with both perks it is played only once
		if (!this.getContainer().hasSkill("perk.rf_deep_impact"))
			::NWM.Hammer.playArmorBreakSound(_targetEntity);
	}}.onTargetHit;

	q.onAnySkillExecuted = @(__original) { function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		__original(_skill, _targetTile, _targetEntity, _forFree);
		if (!this.m.NWM_HasHitThisAttack)
			return;

		local stacks = this.m.NWM_HasBrokenArmorThisAttack ? ::NWM.Hammer.SteadfastStacksOnBreak : 1;
		this.NWM_resetAttack();

		local actor = this.getContainer().getActor();
		if (actor.isAlive())
			this.NWM_addSteadfast(actor, stacks);
	}}.onAnySkillExecuted;

	q.NWM_addSteadfast <- function( _actor, _stacks )
	{
		local effect = _actor.getSkills().getSkillByID("effects.nwm_steadfast");
		if (effect == null)
		{
			effect = ::new("scripts/skills/effects/nwm_steadfast_effect");
			_actor.getSkills().add(effect);
		}

		local before = effect.m.Stacks;
		effect.addStacks(_stacks);
		_actor.getSkills().update();
		if (effect.m.Stacks == before)
			return;	// already at the maximum

		// Flash the Steadfast icon over the character (brushes/nwm_icons.brush); log the bigger, break-based gain
		if (_actor.isPlacedOnMap())
			effect.spawnIcon("nwm_steadfast", _actor.getTile());
		if (_stacks > 1 && !_actor.isHiddenToPlayer())
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_actor) + " stands firm: Steadfast " + ::MSU.Text.colorPositive(effect.m.Stacks + "/" + ::NWM.Hammer.SteadfastMaxStacks));
	}

	q.NWM_resetAttack <- function()
	{
		this.m.NWM_HasHitThisAttack = false;
		this.m.NWM_HasBrokenArmorThisAttack = false;
	}

	// Safety net: hits that were never followed by onAnySkillExecuted (e.g. an attack interrupted by the
	// attacker's death) must not carry over into a later attack
	q.onTurnStart = @(__original) { function onTurnStart()
	{
		__original();
		this.NWM_resetAttack();
	}}.onTurnStart;

	q.onCombatFinished = @(__original) { function onCombatFinished()
	{
		__original();
		this.NWM_resetAttack();
	}}.onCombatFinished;
});
