// Steadfast (granted to the attacker by the reworked Rattle perk, see nwm/hammer/hooks/skills/perks/perk_rf_rattle.nut)
// Per stack: -5% damage taken. Up to 6 stacks. Lasts 2 turns.
// Stacks: 1 per hammer attack that hits (also attacks of opportunity and Rebuke's counterattacks during the
// enemies' turns), 2 for Destroy Armor and Demolish Armor.
//
// Duration: all stacks share one timer of SteadfastDurationTurns turns of this character, reset to the full
// duration whenever stacks are gained. It counts down at the start of each of the character's turns and the effect
// ends when it reaches 0. So stacks gained during your turn (or the enemies' turns after it) protect through your
// next turn and the enemies' turns after it, and expire when the turn after that starts, unless renewed.
this.nwm_steadfast_effect <- ::inherit("scripts/skills/skill", {
	m = {
		Stacks = 0,
		TurnsLeft = 0
	},

	function create()
	{
		this.m.ID = "effects.nwm_steadfast";
		this.m.Name = "Steadfast";
		this.m.Description = "Every blow that lands drives this character\'s weight into the ground behind the hammer. They take less damage while they keep swinging.";
		this.m.Icon = "skills/nwm_steadfast.png";		// gfx/skills
		this.m.IconMini = "nwm_steadfast_mini";			// shown above the HP bar (brushes/nwm_icons.brush)
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
		this.m.IsSerialized = false;
	}

	// Adds stacks (up to the maximum) and renews the duration
	function addStacks( _stacks )
	{
		this.m.Stacks = ::Math.min(::NWM.Hammer.SteadfastMaxStacks, this.m.Stacks + _stacks);
		this.m.TurnsLeft = ::NWM.Hammer.SteadfastDurationTurns;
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

	// Shows the per-stack value; on a character (Stacks > 0) also the current total and the turns left.
	function getTooltip()
	{
		local ret = this.skill.getTooltip();
		local perStack = ::Math.round(::NWM.Hammer.SteadfastDamageTakenPerStack * 100);
		local current = this.m.Stacks > 0 ? " (currently " + ::MSU.Text.colorPositive(::Math.round((1.0 - this.getDamageReceivedMult()) * 100) + "%") + ")" : "";
		local duration = this.m.TurnsLeft > 0
			? ::MSU.Text.colorPositive(this.m.TurnsLeft) + " more " + (this.m.TurnsLeft == 1 ? "[turn|Concept.Turn]" : "[turns|Concept.Turn]")
			: ::MSU.Text.colorPositive(::NWM.Hammer.SteadfastDurationTurns) + " [turns|Concept.Turn]";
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
				text = ::Reforged.Mod.Tooltips.parseString("Up to " + ::NWM.Hammer.SteadfastMaxStacks + " stacks. Lasts " + duration + ", renewed whenever stacks are gained")
			}
		]);
		return ret;
	}

	function onUpdate( _properties )
	{
		_properties.DamageReceivedTotalMult *= this.getDamageReceivedMult();
	}

	// Counts down at the start of this character's turns (see the header)
	function onTurnStart()
	{
		this.m.TurnsLeft--;
		if (this.m.TurnsLeft <= 0)
			this.removeSelf();
	}
});
