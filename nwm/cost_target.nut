// =====================================================================================================
// Target-dependent skill costs
// =====================================================================================================
// Some perks change a skill's cost depending on WHO it is used against:
//   - Concussive Strikes (Mace, 1H): Bash / Knock Out cost 1 AP less against Controlled targets
//   - Swift Stabs (Dagger):          dagger attacks against the enemy you just hit cost 1 AP less
//   - Between the Ribs (Dagger):     Puncture costs 4 less Fatigue per ally next to the target
//
// The game fixes a skill's cost before a target is chosen, so this works through a "cost target" stored on the
// skill (m.NWM_CostTarget). getActionPointCost() / getFatigueCost() run every registered modifier against it:
//   1. Charge:    while use() runs, the cost target is the attacked entity -> the cost actually paid is modified.
//   2. Preview:   while hovering a target, the cost target is the hovered entity -> the AP / Fatigue preview
//                 shows the modified cost.
//   3. Selection: if the skill is only affordable at a reduced cost, it still counts as affordable while such a
//                 target is in range, and then only those targets can be chosen.
// Without a cost target (skill bar, tooltips) the skill shows its normal cost.
//
// Usage:
//   ::NWM.CostTarget.addAPModifier(function( _skill, _target, _cost ) { return _cost; });
//   ::NWM.CostTarget.addFatigueModifier(function( _skill, _target, _cost ) { return _cost; });
//   ::NWM.CostTarget.hookSkill("scripts/skills/actives/<skill>");
// Every modifier runs for every hooked skill, so each modifier checks itself whether it applies to _skill.
// =====================================================================================================

::NWM.CostTarget <- {
	APModifiers = [],
	FatigueModifiers = [],
	HookedScripts = {},		// scripts already hooked (each skill is hooked once, however many perks use it)

	function addAPModifier( _func )
	{
		this.APModifiers.push(_func);
	}

	function addFatigueModifier( _func )
	{
		this.FatigueModifiers.push(_func);
	}

	// ---- Cost calculation

	function modifyAP( _skill, _cost )
	{
		local target = _skill.m.NWM_CostTarget;
		if (target == null || !target.isAlive())
			return _cost;
		foreach (func in this.APModifiers)
			_cost = func(_skill, target, _cost);
		return _cost;
	}

	function modifyFatigue( _skill, _cost )
	{
		local target = _skill.m.NWM_CostTarget;
		if (target == null || !target.isAlive())
			return _cost;
		foreach (func in this.FatigueModifiers)
			_cost = func(_skill, target, _cost);
		return _cost;
	}

	// The entity on _tile, or null
	function getEntityOnTile( _tile )
	{
		return _tile != null && _tile.IsOccupiedByActor ? _tile.getEntity() : null;
	}

	// Whether the owner of _skill can pay its cost against _target (null = the normal, unmodified cost).
	// Same check as vanilla skill.isAffordable().
	function canAffordAgainst( _skill, _target )
	{
		local saved = _skill.m.NWM_CostTarget;
		_skill.m.NWM_CostTarget = _target;
		local actor = _skill.getContainer().getActor();
		local ret = _skill.getActionPointCost() + actor.getCurrentProperties().AdditionalActionPointCost <= actor.getActionPoints()
			&& _skill.getFatigueCost() + actor.getFatigue() <= actor.getFatigueMax();
		_skill.m.NWM_CostTarget = saved;
		return ret;
	}

	// Whether some valid target in range of _skill makes it affordable (part 3). onVerifyTarget (hooked below)
	// already rejects targets the skill cannot be afforded against, so this only adds the range check.
	function hasAffordableTarget( _skill )
	{
		local actor = _skill.getContainer().getActor();
		if (!actor.isPlacedOnMap())
			return false;

		local myTile = actor.getTile();
		foreach (faction in ::Tactical.Entities.getAllInstances())
		{
			foreach (other in faction)
			{
				if (!other.isPlacedOnMap() || other.getID() == actor.getID())
					continue;
				local tile = other.getTile();
				local distance = myTile.getDistanceTo(tile);
				if (distance >= _skill.getMinRange() && distance <= _skill.getMaxRange() && _skill.onVerifyTarget(myTile, tile))
					return true;
			}
		}
		return false;
	}

	// Pushes the AP / Fatigue preview of _skill to the turn sequence bar (only for the active, player-controlled entity)
	function updateCostPreview( _skill )
	{
		local actor = _skill.getContainer().getActor();
		if (!actor.isPlayerControlled() || !::Tactical.TurnSequenceBar.isActiveEntity(actor))
			return;

		local ap = _skill.getActionPointCost();
		local fatigue = _skill.getFatigueCost();
		local key = ap * 10000 + fatigue;
		if (key == _skill.m.NWM_PreviewKey)
			return;	// the game calls the hover callback every frame; only update when the cost changes

		_skill.m.NWM_PreviewKey = key;
		::Tactical.TurnSequenceBar.setActiveEntityCostsPreview({
			ActionPoints = ap,
			Fatigue = fatigue,
			SkillID = _skill.getID()
		});
	}

	// ---- Hooks

	function hookSkill( _script )
	{
		if (_script in this.HookedScripts)
			return;
		this.HookedScripts[_script] <- true;

		::NWM.HooksMod.hook(_script, function(q) {
			q.m.NWM_CostTarget <- null;		// entity the current cost is calculated for (see above)
			q.m.NWM_PreviewKey <- -1;		// last cost pushed to the preview bar
			q.m.NWM_IsFreeUse <- false;		// true while use() runs for free (attacks of opportunity, Rebuke, Follow Up...)

			q.getActionPointCost = @(__original) { function getActionPointCost()
			{
				return ::NWM.CostTarget.modifyAP(this, __original());
			}}.getActionPointCost;

			q.getFatigueCost = @(__original) { function getFatigueCost()
			{
				return ::NWM.CostTarget.modifyFatigue(this, __original());
			}}.getFatigueCost;

			// 1. Charge
			q.use = @(__original) { function use( _targetTile, _forFree = false )
			{
				this.m.NWM_CostTarget = ::NWM.CostTarget.getEntityOnTile(_targetTile);
				this.m.NWM_IsFreeUse = _forFree;
				local ret = __original(_targetTile, _forFree);
				this.m.NWM_IsFreeUse = false;
				this.m.NWM_CostTarget = null;
				this.m.NWM_PreviewKey = -1;
				return ret;
			}}.use;

			// 2. Preview while hovering
			q.onTargetSelected = @(__original) { function onTargetSelected( _targetTile )
			{
				__original(_targetTile);
				this.m.NWM_CostTarget = ::NWM.CostTarget.getEntityOnTile(_targetTile);
				::NWM.CostTarget.updateCostPreview(this);
			}}.onTargetSelected;

			q.onTargetDeselected = @(__original) { function onTargetDeselected()
			{
				__original();
				this.m.NWM_CostTarget = null;
				::NWM.CostTarget.updateCostPreview(this);
				this.m.NWM_PreviewKey = -1;
			}}.onTargetDeselected;

			// 3. Selection when only a reduced cost is affordable
			q.isAffordable = @(__original) { function isAffordable()
			{
				if (__original())
					return true;
				if (this.m.NWM_CostTarget != null)
					return false;	// a specific target was already considered by __original
				return ::NWM.CostTarget.hasAffordableTarget(this);
			}}.isAffordable;

			// When the normal cost is not affordable, only targets that make the skill affordable are valid.
			// Free uses cost nothing, so they skip this: vanilla use() also runs onVerifyTarget for attacks of
			// opportunity, which happen on the enemy's turn when the owner usually has few AP left.
			q.onVerifyTarget = @(__original) { function onVerifyTarget( _originTile, _targetTile )
			{
				if (!__original(_originTile, _targetTile))
					return false;
				if (this.m.NWM_IsFreeUse || ::NWM.CostTarget.canAffordAgainst(this, null))
					return true;

				local target = ::NWM.CostTarget.getEntityOnTile(_targetTile);
				return target != null && ::NWM.CostTarget.canAffordAgainst(this, target);
			}}.onVerifyTarget;

			q.onTurnEnd = @(__original) { function onTurnEnd()
			{
				__original();
				this.m.NWM_CostTarget = null;
				this.m.NWM_PreviewKey = -1;
			}}.onTurnEnd;
		});
	}
};
