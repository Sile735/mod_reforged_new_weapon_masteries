// T4 Dagger Mastery
// Unchanged from Reforged: skills build up 25% less Fatigue; Stab, Puncture, Deathblow and the Estoc's Stab,
// Perforate and Skewer cost 1 AP less
// (vanilla IsSpecializedInDaggers, handled by the skills themselves). Swift Stab only gets the Fatigue part.
//
// Changed: dagger attacks ALWAYS ignore all of the target's Reach Advantage. Reforged only allowed it on your own
// turn against targets acting after you this round; now it works on every dagger attack you make, attacks of
// opportunity included. It does not change the enemy's Reach when they attack you.
//
// New: Stab (one-handed Northern Daggers and the Estoc) and Swift Stab are better against armor the faster you are
// than the target: +1% armor ignore and +1% damage to armor (points added to the weapon's own) per 3 points of
// current Initiative over the target's (::NWM.Dagger.MasteryInitiativePerPct). No cap; no penalty when slower.
// Puncture (already ignores all armor) and Skewer (already scales with Initiative) are left out on purpose.
::NWM.HooksMod.hook("scripts/skills/perks/perk_mastery_dagger", function(q) {
	// Replaces Reforged's version (which also checked the target's turn and the active entity)
	q.onAnySkillUsed = @() { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (!_skill.isAttack() || _skill.isRanged() || !::NWM.Dagger.isDagger(_skill.getItem()))
			return;
		_properties.OffensiveReachIgnore += 999;	// as Reforged: effectively ignores any Reach Advantage

		if (_targetEntity == null || !::NWM.Dagger.isMasteryArmorSkill(_skill))
			return;

		// The attack's Fatigue is already spent when it lands; add it back so the hit uses the Initiative you had
		// when you chose it (same as vanilla Skewer)
		local actor = this.getContainer().getActor();
		local fatigueBack = _skill.getFatigueCost() * actor.getCurrentProperties().FatigueToInitiativeRate;
		local bonus = ::NWM.Dagger.getMasteryArmorBonus(actor, _targetEntity, fatigueBack);
		if (bonus <= 0)
			return;

		_properties.DamageDirectAdd += bonus;
		local weaponArmorMult = _skill.getItem().getArmorDamageMult();
		if (weaponArmorMult > 0)
			_properties.DamageArmorMult *= (weaponArmorMult + bonus) / weaponArmorMult;
	}}.onAnySkillUsed;

	// Shows the bonus against the hovered target
	q.onGetHitFactors = @(__original) { function onGetHitFactors( _skill, _targetTile, _tooltip )
	{
		__original(_skill, _targetTile, _tooltip);
		if (!_targetTile.IsOccupiedByActor || !::NWM.Dagger.isMasteryArmorSkill(_skill))
			return;

		local bonus = ::NWM.Dagger.getMasteryArmorBonus(this.getContainer().getActor(), _targetTile.getEntity());
		if (bonus <= 0)
			return;

		_tooltip.push({
			icon = "ui/tooltips/positive.png",
			text = ::MSU.Text.colorPositive("+" + ::Math.round(bonus * 100) + "%") + " against armor (" + this.getName() + ")"
		});
	}}.onGetHitFactors;
});
