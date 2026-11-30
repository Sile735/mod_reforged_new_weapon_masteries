// T6 Mauler (Reforged perk, reworked). Cleaver hits apply 2 extra Bleeding stacks (Reforged: 1). Reforged's 33% chance
// to inflict an injury against targets with 3+ Bleeding stacks is gone. Instead, when a hit leaves the target at
// 8 / 16 / 24 or more Bleeding stacks, it suffers a random Mauler injury it does not have yet
// (::NWM.Cleaver.applyMaulerInjuries).
//
// The injury check waits until the attack is over (onAnySkillExecuted): the attack's own Bleeding stack (vanilla
// Cleave adds it after the hit) must be counted too. Targets hit by this attack are collected in onTargetHit.
// MSU also reports free attacks (attacks of opportunity) through onAnySkillExecuted, so they count as well.
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_mauler", function(q) {
	q.m.NWM_HitTargets <- [];

	// Reforged's injury roll - removed
	q.onBeforeTargetHit = @() { function onBeforeTargetHit( _skill, _targetEntity, _hitInfo )
	{
	}}.onBeforeTargetHit;

	q.onTargetHit = @() { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		if (!_targetEntity.isAlive() || !this.isSkillValid(_skill) || !this.RF_isNewSkillUseOrEntity(_targetEntity))
			return;

		if (_damageInflictedHitpoints >= ::Const.Combat.MinDamageToApplyBleeding && !_targetEntity.getCurrentProperties().IsImmuneToBleeding)
		{
			for (local i = 0; i < ::NWM.Cleaver.MaulerBleedStacks; i++)
			{
				if (!_targetEntity.isAlive())
					break;
				_targetEntity.getSkills().add(::new("scripts/skills/effects/bleeding_effect"));
			}
		}

		if (_targetEntity.isAlive())
			this.m.NWM_HitTargets.push(::MSU.asWeakTableRef(_targetEntity));
	}}.onTargetHit;

	q.onAnySkillExecuted = @(__original) { function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		__original(_skill, _targetTile, _targetEntity, _forFree);
		local targets = this.m.NWM_HitTargets;
		this.m.NWM_HitTargets = [];
		foreach (target in targets)
		{
			if (!::MSU.isNull(target))
				::NWM.Cleaver.applyMaulerInjuries(target);
		}
	}}.onAnySkillExecuted;

	q.onCombatFinished = @(__original) { function onCombatFinished()
	{
		__original();
		this.m.NWM_HitTargets = [];
	}}.onCombatFinished;

	q.onQueryTooltip = @() { function onQueryTooltip( _skill, _tooltip )
	{
		if (!this.isSkillValid(_skill))
			return;

		_tooltip.push({
			id = 100,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString("Inflicts " + ::MSU.Text.colorNegative(::NWM.Cleaver.MaulerBleedStacks) + " additional stacks of [$ $|Skill+bleeding_effect] due to " + ::Reforged.NestedTooltips.getNestedPerkName(this))
		});
	}}.onQueryTooltip;
});
