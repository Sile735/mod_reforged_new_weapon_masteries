// T3 Rattle (Reforged: hammer hits apply Rattled - kept, Rattled now stacks, see effects/rf_rattled_effect.nut)
// Added: each hammer attack that hits grants a stack of Steadfast (-5% damage taken, up to 6 stacks, lasting 2 of your
// turns, each stack on its own timer, see scripts/skills/effects/nwm_steadfast_effect.nut). Destroy Armor and Demolish Armor (::NWM.Hammer.ArmorSkills) grant 2 stacks instead of 1.
//
// Stacks are counted per attack, not per target: Shatter hitting three enemies grants 1 stack. The hits of an
// attack are collected in onTargetHit and turned into stacks once the attack is over (onAnySkillExecuted).
// Every hammer attack counts, also during the enemies' turns: attacks of opportunity and Rebuke's counterattacks
// are free uses of the attack skill (skill.useForFree -> use), so MSU calls onAnySkillExecuted for them as well.
// Stacks gained during an enemy turn protect for the rest of it and through your next turn (their own timer).
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_rattle", function(q) {
	q.m.NWM_StacksThisAttack <- 0;	// Steadfast stacks the attack in progress has earned so far (0 = no hit yet)

	q.onTargetHit = @(__original) { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		__original(_skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor);
		if (!::NWM.Hammer.isHammerAttack(_skill))
			return;

		local stacks = ::NWM.Hammer.ArmorSkills.find(_skill.getID()) != null ? ::NWM.Hammer.SteadfastStacksArmorSkills : 1;
		this.m.NWM_StacksThisAttack = ::Math.max(this.m.NWM_StacksThisAttack, stacks);
	}}.onTargetHit;

	q.onAnySkillExecuted = @(__original) { function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		__original(_skill, _targetTile, _targetEntity, _forFree);
		local stacks = this.m.NWM_StacksThisAttack;
		if (stacks == 0)
			return;

		this.m.NWM_StacksThisAttack = 0;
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

		// Always a change: at the maximum the new stacks replace the oldest ones (fresh timers)
		effect.addStacks(_stacks);
		_actor.getSkills().update();

		// Flash the Steadfast icon over the character (brushes/nwm_icons.brush); log the bigger, armor skill gain
		if (_actor.isPlacedOnMap())
			effect.spawnIcon("nwm_steadfast", _actor.getTile());
		if (_stacks > 1 && !_actor.isHiddenToPlayer())
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_actor) + " stands firm: Steadfast " + ::MSU.Text.colorPositive(effect.m.Stacks + "/" + ::NWM.Hammer.SteadfastMaxStacks));
	}

	// Safety net: hits that were never followed by onAnySkillExecuted (e.g. an attack interrupted by the
	// attacker's death) must not carry over into a later attack
	q.onTurnStart = @(__original) { function onTurnStart()
	{
		__original();
		this.m.NWM_StacksThisAttack = 0;
	}}.onTurnStart;

	q.onCombatFinished = @(__original) { function onCombatFinished()
	{
		__original();
		this.m.NWM_StacksThisAttack = 0;
	}}.onCombatFinished;
});
