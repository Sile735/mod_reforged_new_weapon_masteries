// T7 Swift Stabs (rework of Reforged's perk)
//
// The chain: after you hit an enemy with ANY weapon on your turn and it survives, your dagger attacks against that
// enemy cost 1 AP less (min 2) for the rest of the turn. The discount itself is a target-dependent cost
// (::NWM.Dagger, nwm/dagger/dagger_helpers.nut), so it only applies against the chain target.
//   - A miss does not end the chain (Reforged: it did).
//   - The opening hit can come from another weapon: swapping to a dagger afterwards keeps the chain, so a mace
//     user can bash, swap to a Qatal and Deathblow at a discount. Swapping away from the dagger ends it.
//   - It ends when the target dies, when you attack another target, use any skill that is not a dagger attack
//     (except the attack that just opened the chain), wait, or end your turn. A hit on another enemy then opens
//     a new chain on that enemy.
//   - Free attacks (attacks of opportunity) neither open nor end the chain.
// Reforged's version instead discounted every dagger attack after any dagger hit; all of its event functions are
// replaced here.
//
// Northern Daggers (::NWM.Dagger.isNorthernDagger) gain the Swift Stab skill (scripts/skills/actives/nwm_swift_stab_skill.nut).
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_swift_stabs", function(q) {
	q.m.NWM_ChainTargetID <- null;		// ID of the enemy the chain is on; null = no chain
	q.m.NWM_OpenedBy <- null;			// the attack whose hit (re)opened the chain, until that attack has fully executed
	q.m.NWM_HasDrawnDagger <- false;	// a dagger was in the main hand since the chain opened (swapping away ends it)

	q.create = @(__original) { function create()
	{
		__original();
		this.m.Description = "An opening has been found. Strike again before it closes!";
	}}.create;

	// ---- Chain state

	// The living enemy the chain is on, or null
	q.NWM_getChainTarget <- function()
	{
		if (this.m.NWM_ChainTargetID == null)
			return null;
		local target = ::Tactical.getEntityByID(this.m.NWM_ChainTargetID);
		if (target == null || !target.isAlive() || target.isDying() || !target.isPlacedOnMap())
			return null;
		return target;
	}

	q.NWM_isChainTarget <- function( _entity )
	{
		local target = this.NWM_getChainTarget();
		return target != null && _entity != null && target.getID() == _entity.getID();
	}

	q.NWM_endChain <- function()
	{
		this.m.NWM_ChainTargetID = null;
		this.m.NWM_OpenedBy = null;
		this.m.NWM_HasDrawnDagger = false;
	}

	q.NWM_isOwnTurn <- function()
	{
		return ::Tactical.isActive() && ::Tactical.TurnSequenceBar.isActiveEntity(this.getContainer().getActor());
	}

	// ---- Status effect row: visible while a chain is on

	q.isHidden = @() { function isHidden()
	{
		return this.NWM_getChainTarget() == null;
	}}.isHidden;

	q.getTooltip = @() { function getTooltip()
	{
		local ret = this.skill.getTooltip();
		local target = this.NWM_getChainTarget();
		if (target == null)
			return ret;

		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/action_points.png",
			text = ::Reforged.Mod.Tooltips.parseString("Dagger attacks against " + ::Reforged.NestedTooltips.getNestedEntityName(target) + " cost " + ::MSU.Text.colorPositive(::NWM.Dagger.SwiftStabsAPDiscount) + " less [Action Point|Concept.ActionPoints], to a minimum of " + ::MSU.Text.colorPositive(::NWM.Dagger.SwiftStabsAPMin))
		});
		ret.push({
			id = 20,
			type = "text",
			icon = "ui/icons/warning.png",
			text = ::Reforged.Mod.Tooltips.parseString("Lost when the target dies, or when you attack another target, put away your dagger, use any other skill, [wait|Concept.Wait] or end your [turn|Concept.Turn]")
		});
		return ret;
	}}.getTooltip;

	// ---- Opening and keeping the chain

	// The discount is a target-dependent cost (dagger_helpers.nut), not a change to the skills themselves
	q.onAfterUpdate = @() { function onAfterUpdate( _properties )
	{
	}}.onAfterUpdate;

	// Any hit on your own turn opens the chain on that enemy (or moves it there); a kill ends it
	q.onTargetHit = @() { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		if (!_skill.isAttack() || !this.NWM_isOwnTurn())
			return;

		if (!_targetEntity.isAlive() || _targetEntity.isDying())
		{
			this.NWM_endChain();
			return;
		}

		this.m.NWM_ChainTargetID = _targetEntity.getID();
		this.m.NWM_OpenedBy = _skill;
		this.m.NWM_HasDrawnDagger = ::NWM.Dagger.isDagger(this.getContainer().getActor().getMainhandItem());
	}}.onTargetHit;

	// A miss does not end the chain
	q.onTargetMissed = @() { function onTargetMissed( _skill, _targetEntity )
	{
	}}.onTargetMissed;

	// After a skill has fully executed (after delayed effects such as Swift Stab's dash): the chain survives only
	// the attack that just opened it, or a dagger attack against the chain target. Anything else ends it.
	q.onAnySkillExecutedFully = @() { function onAnySkillExecutedFully( _skill, _targetTile, _targetEntity, _forFree )
	{
		if (_forFree || !this.NWM_isOwnTurn())
			return;

		local openedBy = this.m.NWM_OpenedBy;
		this.m.NWM_OpenedBy = null;
		if (this.m.NWM_ChainTargetID == null || openedBy == _skill)
			return;

		if (::NWM.Dagger.isDaggerAttack(_skill) && this.NWM_isChainTarget(_targetEntity))
			return;

		this.NWM_endChain();
	}}.onAnySkillExecutedFully;

	// Swapping to a dagger keeps the chain; putting the dagger away again ends it
	q.onUpdate = @(__original) { function onUpdate( _properties )
	{
		__original(_properties);
		if (this.m.NWM_ChainTargetID == null)
			return;

		if (::NWM.Dagger.isDagger(this.getContainer().getActor().getMainhandItem()))
			this.m.NWM_HasDrawnDagger = true;
		else if (this.m.NWM_HasDrawnDagger)
			this.NWM_endChain();
	}}.onUpdate;

	// Reforged ended the effect on any item action; swaps are handled in onUpdate now
	q.onPayForItemAction = @() { function onPayForItemAction( _skill, _items )
	{
	}}.onPayForItemAction;

	q.onWaitTurn = @() { function onWaitTurn()
	{
		this.NWM_endChain();
	}}.onWaitTurn;

	q.onTurnStart = @(__original) { function onTurnStart()
	{
		__original();
		this.NWM_endChain();
	}}.onTurnStart;

	q.onTurnEnd = @() { function onTurnEnd()
	{
		this.NWM_endChain();
	}}.onTurnEnd;

	q.onCombatFinished = @() { function onCombatFinished()
	{
		this.skill.onCombatFinished();
		this.NWM_endChain();
	}}.onCombatFinished;

	// ---- Swift Stab for Northern Daggers

	q.onEquip = @(__original) { function onEquip( _item )
	{
		__original(_item);
		if (!::NWM.Dagger.isNorthernDagger(_item))
			return;

		// onAdded and the game's own equip event can both get here for the same weapon
		foreach (s in _item.getSkills())
		{
			if (s.getID() == "actives.nwm_swift_stab")
				return;
		}

		_item.addSkill(::Reforged.new("scripts/skills/actives/nwm_swift_stab_skill", function(o) {
			o.m.DirectDamageMult = _item.m.DirectDamageMult;
		}));
	}}.onEquip;

	// Learned while already holding a Northern Dagger
	q.onAdded = @(__original) { function onAdded()
	{
		__original();
		local weapon = this.getContainer().getActor().getMainhandItem();
		if (weapon != null)
			this.onEquip(weapon);
	}}.onAdded;

	// Perk removed (e.g. perk refund): take Swift Stab away again
	q.onRemoved = @(__original) { function onRemoved()
	{
		__original();
		local weapon = this.getContainer().getActor().getMainhandItem();
		if (weapon == null)
			return;

		foreach (s in weapon.getSkills())
		{
			if (s.getID() == "actives.nwm_swift_stab")
			{
				weapon.removeSkill(s);
				break;
			}
		}
	}}.onRemoved;
});
