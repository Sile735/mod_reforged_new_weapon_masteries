// Steadfast (granted to the attacker by the reworked Rattle perk, see nwm/hammer/hooks/skills/perks/perk_rf_rattle.nut)
// Per stack: -5% damage taken. Up to 6 stacks. Each stack lasts 2 turns on its own.
// Stacks: 1 per hammer attack that hits (also attacks of opportunity and Rebuke's counterattacks during the
// enemies' turns), 2 for Destroy Armor and Demolish Armor.
//
// Duration: every gain is a batch with its own timer of SteadfastDurationTurns turns of this character. The timers
// count down at the start of each of the character's turns and a batch is gone when its timer reaches 0. So stacks
// gained during your turn (or the enemies' turns after it) protect through your next turn and the enemies' turns
// after it, and expire when the turn after that starts. A new gain does not renew older stacks: one hit per turn
// holds 2 stacks, not 6. At the maximum, a new gain pushes out the oldest stacks (new ones replace old ones).
this.nwm_steadfast_effect <- ::inherit("scripts/skills/skill", {
	m = {
		Stacks = 0,			// total of all batches (kept up to date by NWM_sync, read by Rattle and the tooltip)
		Batches = []		// oldest first: { Stacks, TurnsLeft }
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
		this.m.Batches = [];	// own array per instance (the one in m is shared by the class)
	}

	// Adds a batch with the full duration, then trims the oldest stacks down to the maximum
	function addStacks( _stacks )
	{
		this.m.Batches.push({ Stacks = _stacks, TurnsLeft = ::NWM.Hammer.SteadfastDurationTurns });

		local excess = this.getTotal() - ::NWM.Hammer.SteadfastMaxStacks;
		while (excess > 0 && this.m.Batches.len() > 0)
		{
			local oldest = this.m.Batches[0];
			local cut = ::Math.min(excess, oldest.Stacks);
			oldest.Stacks -= cut;
			excess -= cut;
			if (oldest.Stacks <= 0)
				this.m.Batches.remove(0);
		}
		this.NWM_sync();
	}

	function getTotal()
	{
		local total = 0;
		foreach (b in this.m.Batches)
			total += b.Stacks;
		return total;
	}

	function NWM_sync()
	{
		this.m.Stacks = this.getTotal();
	}

	// Stacks that run out at the start of this character's next turn
	function getStacksExpiringNextTurn()
	{
		local n = 0;
		foreach (b in this.m.Batches)
		{
			if (b.TurnsLeft <= 1)
				n += b.Stacks;
		}
		return n;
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

	// Shows the per-stack value; on a character (Stacks > 0) also the current total and what expires next turn.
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
				text = ::Reforged.Mod.Tooltips.parseString("Up to " + ::NWM.Hammer.SteadfastMaxStacks + " stacks. Each stack lasts " + ::MSU.Text.colorPositive(::NWM.Hammer.SteadfastDurationTurns) + " [turns|Concept.Turn]")
			}
		]);

		local expiring = this.getStacksExpiringNextTurn();
		if (expiring > 0)
		{
			ret.push({
				id = 12,
				type = "text",
				icon = "ui/icons/warning.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative(expiring) + (expiring == 1 ? " stack expires" : " stacks expire") + " at the start of your next [turn|Concept.Turn]")
			});
		}
		return ret;
	}

	function onUpdate( _properties )
	{
		_properties.DamageReceivedTotalMult *= this.getDamageReceivedMult();
	}

	// Counts every batch down at the start of this character's turns and drops the ones that ran out
	function onTurnStart()
	{
		local kept = [];
		foreach (b in this.m.Batches)
		{
			b.TurnsLeft--;
			if (b.TurnsLeft > 0)
				kept.push(b);
		}
		this.m.Batches = kept;
		this.NWM_sync();

		if (this.m.Stacks <= 0)
			this.removeSelf();
	}
});
