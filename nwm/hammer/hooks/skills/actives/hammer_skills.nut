// Hammer skills changed by the rework.

// Shatter (two-handed hammers only): vanilla gives -10% chance to hit, -5% with Hammer Mastery.
// Reworked: -5% with Ironbreaker instead (Shatter's bonus moved from the Mastery to Ironbreaker).
::NWM.HooksMod.hook("scripts/skills/actives/shatter_skill", function(q) {
	q.NWM_getHitChanceModifier <- function()
	{
		local bonus = this.getContainer().hasSkill("perk.rf_deep_impact") ? ::NWM.Hammer.ShatterHitChanceBonus : 0;
		return -10 + bonus;
	}

	q.onAnySkillUsed = @() { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (_skill == this)
			_properties.MeleeSkill += this.NWM_getHitChanceModifier();
	}}.onAnySkillUsed;

	// Vanilla adds the hit chance line (id 7) based on Hammer Mastery; it is replaced with the reworked value
	q.getTooltip = @(__original) { function getTooltip()
	{
		local ret = __original();
		foreach (entry in ret)
		{
			if (entry.id == 7 && entry.icon == "ui/icons/hitchance.png")
			{
				entry.text = "Has " + ::MSU.Text.colorNegative(this.NWM_getHitChanceModifier() + "%") + " chance to hit";
				break;
			}
		}
		return ret;
	}}.getTooltip;
});

// Split Shield: its shield damage is the weapon's ShieldDamage, which ignores damage properties. When Ironbreaker's
// discount applies (50% damage), the weapon's ShieldDamage is halved for the duration of this one use. Reforged's
// Fatigue damage on the target is based on the same value, so it is halved as well.
::NWM.HooksMod.hook("scripts/skills/actives/split_shield", function(q) {
	q.onUse = @(__original) { function onUse( _user, _targetTile )
	{
		local weapon = this.getItem();
		if (!::NWM.Hammer.isIronbreakerDiscounted(this) || ::MSU.isNull(weapon))
			return __original(_user, _targetTile);

		local shieldDamage = weapon.m.ShieldDamage;
		weapon.m.ShieldDamage = ::Math.round(shieldDamage * ::NWM.Hammer.IronbreakerDamageMult);
		local ret = __original(_user, _targetTile);
		weapon.m.ShieldDamage = shieldDamage;
		return ret;
	}}.onUse;
});
