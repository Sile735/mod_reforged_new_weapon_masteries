// Crushed (applied by the reworked Bone Breaker perk, see nwm/mace/hooks/skills/perks/perk_rf_bone_breaker.nut)
// Per stack: -5 Melee Defense and -5 Initiative for the rest of the battle.
// "Weakening" (applied by one-handed maces): each stack also lowers Fatigue recovery by 3.
// The maximum number of stacks is the highest maximum of all maces that hit the target (2H: 3, 1H: 5).
this.nwm_crushed_effect <- ::inherit("scripts/skills/skill", {
	m = {
		Stacks = 0,
		MaxStacks = 3,
		IsWeakening = false,
		MeleeDefensePerStack = 5,
		InitiativePerStack = 5,
		FatigueRecoveryPerStack = 3
	},

	function create()
	{
		this.m.ID = "effects.nwm_crushed";
		this.m.Name = "Crushed";
		this.m.Description = "Bones have been cracked and joints battered. This character moves and defends noticeably worse for the rest of the battle.";
		this.m.Icon = "ui/perks/perk_rf_bone_breaker.png";
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
		this.m.IsSerialized = false;
	}

	function addStacks( _stacks, _maxStacks, _isWeakening )
	{
		this.m.MaxStacks = ::Math.max(this.m.MaxStacks, _maxStacks);
		this.m.Stacks = ::Math.min(this.m.MaxStacks, this.m.Stacks + _stacks);
		this.m.IsWeakening = this.m.IsWeakening || _isWeakening;
	}

	function getName()
	{
		return this.m.Name + " (" + this.m.Stacks + "/" + this.m.MaxStacks + ")";
	}

	function getTooltip()
	{
		local ret = this.skill.getTooltip();
		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/melee_defense.png",
				text = ::MSU.Text.colorNegative("-" + this.m.MeleeDefensePerStack * this.m.Stacks) + " Melee Defense"
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/initiative.png",
				text = ::MSU.Text.colorNegative("-" + this.m.InitiativePerStack * this.m.Stacks) + " Initiative"
			}
		]);
		if (this.m.IsWeakening)
		{
			ret.push({
				id = 12,
				type = "text",
				icon = "ui/icons/fatigue.png",
				text = ::MSU.Text.colorNegative("-" + this.m.FatigueRecoveryPerStack * this.m.Stacks) + " Fatigue recovery per turn"
			});
		}
		return ret;
	}

	function onUpdate( _properties )
	{
		_properties.MeleeDefense -= this.m.MeleeDefensePerStack * this.m.Stacks;
		_properties.Initiative -= this.m.InitiativePerStack * this.m.Stacks;
		if (this.m.IsWeakening)
			_properties.FatigueRecoveryRate -= this.m.FatigueRecoveryPerStack * this.m.Stacks;
	}
});
