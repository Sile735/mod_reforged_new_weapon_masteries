// Heavy Hand - Throwing T1 (see nwm/throwing/throwing_helpers.nut).
// Throwing attacks deal +1% damage per 5 Melee Skill; javelins, throwing spears and throwing axes get Heavy Throw.
// Adds the skill to the weapon like Reforged's Flaming Arrows does for bows.
this.perk_nwm_heavy_hand <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.nwm_heavy_hand";
		this.m.Name = ::Const.Strings.PerkName.NWM_HeavyHand;
		this.m.Description = ::Const.Strings.PerkDescription.NWM_HeavyHand;
		this.m.Icon = "ui/perks/perk_nwm_heavy_hand.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
	}

	function onAdded()
	{
		local weapon = this.getContainer().getActor().getMainhandItem();
		if (weapon != null)
			this.onEquip(weapon);
	}

	function onRemoved()
	{
		local weapon = this.getContainer().getActor().getMainhandItem();
		if (!::NWM.Throwing.isThrowingWeapon(weapon))
			return;
		foreach (s in weapon.m.SkillPtrs)
		{
			if (s.getID() == "actives.nwm_heavy_throw")
			{
				weapon.removeSkill(s);
				break;
			}
		}
	}

	function onEquip( _item )
	{
		if (::NWM.Throwing.isThrowingWeapon(_item))
			_item.addSkill(::new("scripts/skills/actives/nwm_heavy_throw_skill"));
	}

	function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (::NWM.Throwing.isThrowingAttack(_skill))
			_properties.DamageTotalMult *= 1.0 + ::NWM.Throwing.getHeavyHandPct(this.getContainer().getActor()) * 0.01;
	}

	function onQueryTooltip( _skill, _tooltip )
	{
		if (!::NWM.Throwing.isThrowingAttack(_skill))
			return;
		local pct = ::NWM.Throwing.getHeavyHandPct(this.getContainer().getActor());
		if (pct <= 0)
			return;
		_tooltip.push({
			id = 16,
			type = "text",
			icon = "ui/icons/damage_dealt.png",
			text = ::Reforged.Mod.Tooltips.parseString("Deals " + ::MSU.Text.colorPositive("+" + pct + "%") + " damage due to [" + this.m.Name + "|Perk+" + this.ClassName + "]")
		});
	}
});
