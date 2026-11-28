// Winded (applied by every one-handed mace hit with the reworked Bone Breaker perk,
// see nwm/mace/hooks/skills/perks/perk_rf_bone_breaker.nut)
// Per stack: -3 Fatigue Recovery for the rest of the battle (players normally recover 15 per turn).
this.nwm_winded_effect <- ::inherit("scripts/skills/skill", {
	m = {
		Stacks = 0,
		MaxStacks = 5,
		FatigueRecoveryPerStack = 3
	},

	function create()
	{
		this.m.ID = "effects.nwm_winded";
		this.m.Name = "Winded";
		this.m.Description = "Blow after blow to the body has knocked the air out of this character. Catching their breath gets harder with every hit.";
		this.m.Icon = "ui/perks/perk_rf_bone_breaker.png";
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
		this.m.IsSerialized = false;
	}

	function addStacks( _stacks, _maxStacks )
	{
		this.m.MaxStacks = ::Math.max(this.m.MaxStacks, _maxStacks);
		this.m.Stacks = ::Math.min(this.m.MaxStacks, this.m.Stacks + _stacks);
	}

	function getName()
	{
		return this.m.Name + " (" + this.m.Stacks + "/" + this.m.MaxStacks + ")";
	}

	function getTooltip()
	{
		local ret = this.skill.getTooltip();
		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/fatigue.png",
			text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("-" + this.m.FatigueRecoveryPerStack * this.m.Stacks) + " [Fatigue Recovery|Concept.FatigueRecovery] per turn")
		});
		return ret;
	}

	function onUpdate( _properties )
	{
		_properties.FatigueRecoveryRate -= this.m.FatigueRecoveryPerStack * this.m.Stacks;
	}
});
