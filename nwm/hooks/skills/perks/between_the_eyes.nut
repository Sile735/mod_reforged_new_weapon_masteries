// ---- Between the Eyes (Reforged, Vicious group)
// Reforged: a 2 AP skill for melee weapons; the next melee attack gets 50% of Melee Skill as chance to hit the head
// and x1.5 damage on a head hit.
// Now: costs 1 AP, is also given to ranged weapons (bows, crossbows, firearms, throwing weapons), and works with ranged
// attacks too, the head chance then scaling off Ranged Skill with the same 50%.

::NWM.BetweenTheEyesAPCost <- 1;

::NWM.HooksMod.hook("scripts/skills/actives/rf_between_the_eyes_skill", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.ActionPointCost = ::NWM.BetweenTheEyesAPCost;
	}}.create;
});

::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_between_the_eyes", function(q) {
	// Melee weapons with an attack of opportunity (as Reforged), plus every ranged weapon
	q.onEquip = @() { function onEquip( _item )
	{
		if (_item.getSlotType() != ::Const.ItemSlot.Mainhand || !_item.isItemType(::Const.Items.ItemType.Weapon))
			return;

		local valid = _item.isItemType(::Const.Items.ItemType.RangedWeapon) || _item.isItemType(::Const.Items.ItemType.MeleeWeapon) && this.getContainer().getAttackOfOpportunity() != null;
		if (valid)
			_item.addSkill(::new("scripts/skills/actives/rf_between_the_eyes_skill"));
	}}.onEquip;
});

::NWM.HooksMod.hook("scripts/skills/effects/rf_between_the_eyes_effect", function(q) {
	q.getTooltip = @() { function getTooltip()
	{
		local ret = this.skill.getTooltip();
		local pct = ::MSU.Text.colorizePct(this.m.MeleeSkillToHeadshotChancePct);
		local chanceStr;
		if (::MSU.isEqual(this.getContainer().getActor(), ::MSU.getDummyPlayer()))
		{
			chanceStr = "chance equal to " + pct + " of your [Melee Skill|Concept.MeleeSkill] (melee) or [Ranged Skill|Concept.RangeSkill] (ranged)";
		}
		else
		{
			chanceStr =::MSU.Text.colorizeValue(this.NWM_getHeadshotChanceAdd(false), {AddSign = true, AddPercent = true}) + " (melee) or " + ::MSU.Text.colorizeValue(this.NWM_getHeadshotChanceAdd(true), {AddSign = true, AddPercent = true}) + " (ranged) chance";
		}
		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/chance_to_hit_head.png",
			text = ::Reforged.Mod.Tooltips.parseString("The next attack has a " + chanceStr + " to hit the head and deals " + ::MSU.Text.colorizeMultWithText(this.m.HeadshotDamageMult) + " damage on such a hit")
		});

		ret.push({
			id = 20,
			type = "text",
			icon = "ui/icons/warning.png",
			text = ::Reforged.Mod.Tooltips.parseString("Will expire upon [waiting|Concept.Wait] or ending your [turn|Concept.Turn]")
		});

		return ret;
	}}.getTooltip;

	q.onAnySkillUsed = @() { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (this.isSkillValid(_skill))
		{
			_properties.HitChance[::Const.BodyPart.Head] += this.NWM_getHeadshotChanceAdd(_skill.isRanged());
			_properties.DamageAgainstMult[::Const.BodyPart.Head] *= this.getHeadshotDamageMult();
		}
	}}.onAnySkillUsed;

	// Same 50% as Reforged, of Ranged Skill for ranged attacks and of Melee Skill for melee ones
	q.NWM_getHeadshotChanceAdd <- function( _isRanged )
	{
		local props = this.getContainer().getActor().getCurrentProperties();
		local skill = _isRanged ? props.getRangedSkill() : props.getMeleeSkill();
		return ::Math.max(0, ::Math.floor(skill * this.m.MeleeSkillToHeadshotChancePct));
	}

	// Kept for anything that calls Reforged's version: the melee value
	q.getHeadshotChanceAdd = @() { function getHeadshotChanceAdd()
	{
		return this.NWM_getHeadshotChanceAdd(false);
	}}.getHeadshotChanceAdd;

	q.isSkillValid = @() { function isSkillValid( _skill )
	{
		return _skill.isAttack();
	}}.isSkillValid;
});

::NWM.FirstWorldInit.push(function() {
	local description = ::UPD.getDescription({
		Fluff = "Like splitting butter!",
		Requirement = "Attack",
		Effects = [{
			Type = ::UPD.EffectType.Active,
			Description = [
				"Unlocks the [$ $|Skill+rf_between_the_eyes_skill] skill for melee and ranged weapons. Costs " + ::MSU.Text.colorPositive(::NWM.BetweenTheEyesAPCost) + " [Action Point|Concept.ActionPoints].",
				"Your next attack gains " + ::MSU.Text.colorPositive("50%") + " of your [Melee Skill|Concept.MeleeSkill] (melee) or [Ranged Skill|Concept.RangeSkill] (ranged) as chance to hit the head, and deals " + ::MSU.Text.colorPositive("50%") + " more damage on such a hit."
			]
		}]
	});
	::UPD.setDescription("perk.rf_between_the_eyes", "RF_BetweenTheEyes", ::Reforged.Mod.Tooltips.parseString(description));
});
