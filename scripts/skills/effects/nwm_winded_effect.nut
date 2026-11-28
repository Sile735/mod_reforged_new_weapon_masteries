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
		this.m.Icon = "skills/nwm_winded.png";		// gfx/skills
		this.m.IconMini = "nwm_winded_mini";		// shown above the HP bar (brushes/nwm_icons.brush)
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

	// Shows the per-stack value; on a character (Stacks > 0) also the current total in brackets.
	// The perk description only links to this effect, so the numbers live here.
	function getTooltip()
	{
		local ret = this.skill.getTooltip();
		local total = this.m.Stacks > 0 ? " (currently " + ::MSU.Text.colorNegative("-" + this.m.FatigueRecoveryPerStack * this.m.Stacks) + ")" : "";
		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/fatigue.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("-" + this.m.FatigueRecoveryPerStack) + " [Fatigue Recovery|Concept.FatigueRecovery] per stack" + total)
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Lasts until the end of the battle. Up to " + this.m.MaxStacks + " stacks"
			},
			{
				id = 12,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Removed when this character uses [Recover|Skill+recover_skill]")
			}
		]);
		return ret;
	}

	function onUpdate( _properties )
	{
		_properties.FatigueRecoveryRate -= this.m.FatigueRecoveryPerStack * this.m.Stacks;
	}

	// Catching your breath: using Recover removes all stacks (MSU event, fires after the skill was used)
	function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		if (_skill.getID() == "actives.recover")
			this.removeSelf();
	}
});
