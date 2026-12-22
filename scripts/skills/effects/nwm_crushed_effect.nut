// Crushed (applied by every mace hit with the reworked Bone Breaker perk,
// see nwm/mace/hooks/skills/perks/perk_rf_bone_breaker.nut)
// Per stack: -5 Melee Skill and -5 Initiative until the battle ends or the character uses Recover.
// Up to ::NWM.Mace.CrushedMaxStacks (5) stacks, from one- and two-handed maces alike.
this.nwm_crushed_effect <- ::inherit("scripts/skills/skill", {
	m = {
		Stacks = 0,
		MaxStacks = 5,	// set from ::NWM.Mace.CrushedMaxStacks by addStacks
		MeleeSkillPerStack = 5,
		InitiativePerStack = 5
	},

	function create()
	{
		this.m.ID = "effects.nwm_crushed";
		this.m.Name = "Crushed";
		this.m.Description = "Bones have been cracked and joints battered. This character moves and strikes noticeably worse until they take a moment to steady themselves.";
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
				icon = "ui/icons/melee_skill.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("-" + this.m.MeleeSkillPerStack) + " [Melee Skill|Concept.MeleeSkill] per stack" + total(this.m.MeleeSkillPerStack))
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
				text = "Lasts until the end of the battle. Up to " + ::NWM.Mace.CrushedMaxStacks + " stacks"
			},
			{
				id = 13,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Removed when this character uses [Recover|Skill+recover_skill]")
			}
		]);
		return ret;
	}

	function onUpdate( _properties )
	{
		_properties.MeleeSkill -= this.m.MeleeSkillPerStack * this.m.Stacks;
		_properties.Initiative -= this.m.InitiativePerStack * this.m.Stacks;
	}

	// Steadying yourself: using Recover removes all stacks, like Winded (MSU event, fires after the skill was used).
	// A plain removeSelf is safe with Stack Based Skills: it leaves status effects to the original removeSelf.
	function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		if (_skill.getID() == "actives.recover")
			this.removeSelf();
	}
});
