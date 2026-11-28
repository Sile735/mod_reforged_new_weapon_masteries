// Steadfast (granted to the attacker by the reworked Rattle perk, see nwm/hammer/hooks/skills/perks/perk_rf_rattle.nut)
// Per stack: -5% damage taken. Up to 4 stacks. Lasts until the character's next turn.
// Stacks: 1 per hammer attack that hits (also attacks of opportunity and Rebuke's counterattacks during the
// enemies' turns), 2 when Destroy Armor or Demolish Armor fully breaks a heavy armor piece.
this.nwm_steadfast_effect <- ::inherit("scripts/skills/skill", {
	m = {
		Stacks = 0
	},

	function create()
	{
		this.m.ID = "effects.nwm_steadfast";
		this.m.Name = "Steadfast";
		this.m.Description = "Every blow that lands drives this character\'s weight into the ground behind the hammer. They take less damage until their next turn.";
		this.m.Icon = "skills/nwm_steadfast.png";		// gfx/skills
		this.m.IconMini = "nwm_steadfast_mini";			// shown above the HP bar (brushes/nwm_icons.brush)
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
		this.m.IsSerialized = false;
	}

	function addStacks( _stacks )
	{
		this.m.Stacks = ::Math.min(::NWM.Hammer.SteadfastMaxStacks, this.m.Stacks + _stacks);
	}

	function getName()
	{
		return this.m.Name + " (" + this.m.Stacks + "/" + ::NWM.Hammer.SteadfastMaxStacks + ")";
	}

	// Damage taken multiplier for the current number of stacks, e.g. 0.85 at 3 stacks
	function getDamageReceivedMult()
	{
		return 1.0 - ::NWM.Hammer.SteadfastDamageTakenPerStack * this.m.Stacks;
	}

	// Shows the per-stack value; on a character (Stacks > 0) also the current total in brackets.
	function getTooltip()
	{
		local ret = this.skill.getTooltip();
		local perStack = ::Math.round(::NWM.Hammer.SteadfastDamageTakenPerStack * 100);
		local current = this.m.Stacks > 0 ? " (currently " + ::MSU.Text.colorPositive(::Math.round((1.0 - this.getDamageReceivedMult()) * 100) + "%") + ")" : "";
		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Takes " + ::MSU.Text.colorPositive(perStack + "%") + " less damage per stack" + current
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Up to " + ::NWM.Hammer.SteadfastMaxStacks + " stacks. Lasts until this character\'s next [turn|Concept.Turn]")
			}
		]);
		return ret;
	}

	function onUpdate( _properties )
	{
		_properties.DamageReceivedTotalMult *= this.getDamageReceivedMult();
	}

	// "Until your next turn": stacks gained during a turn protect through the enemies' turns and expire when
	// this character acts again (new stacks are only gained after this, during the new turn).
	function onTurnStart()
	{
		this.removeSelf();
	}
});
