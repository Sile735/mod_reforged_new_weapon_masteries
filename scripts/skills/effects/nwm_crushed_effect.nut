// Crushed (applied by every mace hit with the reworked Bone Breaker perk,
// see nwm/mace/hooks/skills/perks/perk_rf_bone_breaker.nut)
// Per stack: -5 Melee Defense and -5 Initiative for the rest of the battle.
// The maximum number of stacks is the highest maximum of all maces that hit the target (2H: 3, 1H: 5).
this.nwm_crushed_effect <- ::inherit("scripts/skills/skill", {
	m = {
		Stacks = 0,
		MaxStacks = 3,
		MeleeDefensePerStack = 5,
		InitiativePerStack = 5
	},

	function create()
	{
		this.m.ID = "effects.nwm_crushed";
		this.m.Name = "Crushed";
		this.m.Description = "Bones have been cracked and joints battered. This character moves and defends noticeably worse for the rest of the battle.";
		this.m.Icon = "skills/nwm_crushed.png";		// gfx/skills
		this.m.IconMini = "nwm_crushed_mini";		// shown above the HP bar (brushes/nwm_icons.brush)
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

	// Shows the per-stack values; on a character (Stacks > 0) also the current total in brackets.
	// The perk descriptions only link to this effect, so the numbers live here.
	function getTooltip()
	{
		local ret = this.skill.getTooltip();
		local stacks = this.m.Stacks;
		local total = @(_perStack) stacks > 0 ? " (currently " + ::MSU.Text.colorNegative("-" + _perStack * stacks) + ")" : "";
		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/melee_defense.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("-" + this.m.MeleeDefensePerStack) + " [Melee Defense|Concept.MeleeDefense] per stack" + total(this.m.MeleeDefensePerStack))
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/initiative.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("-" + this.m.InitiativePerStack) + " [Initiative|Concept.Initiative] per stack" + total(this.m.InitiativePerStack))
			},
			{
				id = 12,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Lasts until the end of the battle. Up to " + ::NWM.Mace.CrushedMaxStacks1H + " stacks from one-handed maces, " + ::NWM.Mace.CrushedMaxStacks2H + " from two-handed maces"
			}
		]);
		return ret;
	}

	function onUpdate( _properties )
	{
		_properties.MeleeDefense -= this.m.MeleeDefensePerStack * this.m.Stacks;
		_properties.Initiative -= this.m.InitiativePerStack * this.m.Stacks;
	}
});
