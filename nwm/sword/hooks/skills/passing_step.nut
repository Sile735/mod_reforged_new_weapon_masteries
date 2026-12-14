// Passing Step: unlocked by a successful sword attack against an ADJACENT enemy. No damage type requirement any more
// (Reforged: a cutting attack, which no fencing sword has; Fencer used to remove it).
// Whether the target was adjacent is noted right before the attack resolves (onAnySkillUsed), so killing blows count
// even though the target is gone from the map when the hit registers.
// A dash attack (Lunge) strikes after landing; the game's own "movement finished" event for that landing tile no longer
// closes the step it just unlocked, whatever order the game fires those events in.
::NWM.HooksMod.hook("scripts/skills/actives/rf_passing_step_skill", function(q) {
	q.m.NWM_TargetID <- null;			// the target of the attack being resolved
	q.m.NWM_TargetAdjacent <- false;	// ...and whether it stood next to the attacker
	q.m.NWM_UnlockTile <- null;			// where the attacker stood when the step was unlocked

	q.create = @(__original) { function create()
	{
		__original();
		this.m.RequiredDamageType = null;
	}}.create;

	q.isSkillValid = @() { function isSkillValid( _skill )
	{
		if (!_skill.isAttack() || _skill.isRanged())
			return false;
		if (this.m.RequiredWeaponType == null)
			return true;
		local weapon = _skill.getItem();
		return !::MSU.isNull(weapon) && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(this.m.RequiredWeaponType);
	}}.isSkillValid;

	q.onAnySkillUsed <- function( _skill, _targetEntity, _properties )
	{
		if (_targetEntity == null || !this.isSkillValid(_skill))
			return;
		local actor = this.getContainer().getActor();
		this.m.NWM_TargetID = _targetEntity.getID();
		this.m.NWM_TargetAdjacent = actor.isPlacedOnMap() && _targetEntity.isPlacedOnMap() && actor.getTile().getDistanceTo(_targetEntity.getTile()) == 1;
	}

	q.onTargetHit = @() { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		local actor = this.getContainer().getActor();
		if (!this.isEnabled() || !this.isSkillValid(_skill) || !::Tactical.TurnSequenceBar.isActiveEntity(actor))
			return;
		if (_targetEntity == null || _targetEntity.getID() != this.m.NWM_TargetID || !this.m.NWM_TargetAdjacent)
			return;
		this.m.IsSpent = false;
		this.m.NWM_UnlockTile = actor.isPlacedOnMap() ? actor.getTile() : null;
	}}.onTargetHit;

	q.onMovementFinished = @() { function onMovementFinished()
	{
		local actor = this.getContainer().getActor();
		if (!this.m.IsSpent && this.m.NWM_UnlockTile != null && actor.isPlacedOnMap() && actor.getTile().isSameTileAs(this.m.NWM_UnlockTile))
			return;	// the landing of the dash that unlocked the step
		this.m.IsSpent = true;
		this.m.NWM_UnlockTile = null;
	}}.onMovementFinished;

	q.getTooltip = @(__original) { function getTooltip()
	{
		local ret = __original();
		foreach (entry in ret)
		{
			if (entry.id == 23)
				entry.text = ::MSU.Text.colorNegative("Can only be used immediately after a successful attack against an adjacent enemy");
		}
		return ret;
	}}.getTooltip;
});

// The perk version (given to some enemies) copies its requirements into the skill; drop the damage type there too.
// Enemies that already have no requirements (Goblin Fighters, Assassins, Desert Devils) are unchanged.
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_passing_step", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.RequiredDamageType = null;
	}}.create;
});
