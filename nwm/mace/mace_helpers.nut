// =====================================================================================================
// Mace rework - shared rules and numbers
// =====================================================================================================
// Design: every perk has a shared core plus a one-handed rider (tempo) and a two-handed rider (impact).
//
//  T2 Concussive Strikes - control:  head hits daze.
//                                    1H: attacks on controlled targets cost 1 AP less (see "AP discount" below),
//                                        and hits on them refund 25% of the skill's Fatigue cost.
//                                    2H: stuns from Strike Down / Knock Over daze 1 random adjacent enemy.
//  T4 Mace Mastery       - focus:    vanilla/Reforged (25% less Fatigue, Bear Down, 100% stun, no Polemace
//                                    adjacency penalty).
//                                    1H: +10 Melee Defense until your next turn after stunning.
//                                    2H: +15% armor ignore vs controlled targets.
//  T7 Bone Breaker       - payoff:   every hit adds Crushed (-Melee Defense, -Initiative, whole battle).
//                                    1H: up to 5 Crushed stacks, and every hit also adds Winded (-Fatigue Recovery).
//                                    2H: up to 3 Crushed stacks, guaranteed injury vs controlled targets,
//                                    one additional injury when injuring a stun-immune enemy.
// =====================================================================================================

::NWM.Mace <- {
	// ---- Numbers (all tunable here)
	MasteryGuardMeleeDefense = 10,		// 1H: Melee Defense until your next turn after stunning
	MasteryArmorIgnore = 0.15,			// 2H: additional damage ignoring armor vs controlled targets
	ConcussiveDazeTurns = 1,			// head hits daze for this many turns
	ConcussiveControlledAPDiscount = 1,	// 1H: Bash / Knock Out cost this much less against a controlled target
	ConcussiveControlledFatigueRefund = 0.25,	// 1H: share of the skill's Fatigue cost refunded on a hit against one
	ConcussiveShockwaveDazeTurns = 1,	// 2H: dazes 1 random adjacent enemy when stunning
	CrushedMaxStacks1H = 5,
	CrushedMaxStacks2H = 3,
	WindedMaxStacks = 5,				// 1H Bone Breaker

	// Status effects that count as "controlled" (same list as Reforged's Bear Down)
	ControlEffects = [
		"effects.stunned",
		"effects.dazed",
		"effects.rf_rattled",
		"effects.net",
		"effects.sleeping",
		"effects.staggered",
		"effects.rooted",
		"effects.web"
	],

	// ---- Checks

	// A blunt attack made with a mace
	function isMaceAttack( _skill )
	{
		if (_skill == null || !_skill.isAttack() || !_skill.getDamageType().contains(::Const.Damage.DamageType.Blunt))
			return false;

		local weapon = _skill.getItem();
		return !::MSU.isNull(weapon) && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Mace);
	}

	// Whether the weapon of _skill is two-handed (Polemace included)
	function isTwoHanded( _skill )
	{
		local weapon = _skill.getItem();
		return !::MSU.isNull(weapon) && weapon.isItemType(::Const.Items.ItemType.TwoHanded);
	}

	function isControlled( _target )
	{
		local effects = this.ControlEffects;
		return _target.getSkills().getSkillsByFunction(@(_s) effects.find(_s.getID()) != null).len() != 0;
	}

	// Number of temporary injuries a character currently has (used to detect whether a hit injured it)
	function countInjuries( _target )
	{
		return _target.getSkills().getAllSkillsOfType(::Const.SkillType.TemporaryInjury).len();
	}

	// ---- Effects

	// Applies Dazed for _turns unless the target is immune or already dazed. Returns true if applied.
	function applyDaze( _user, _target, _turns )
	{
		if (!_target.isAlive() || _target.getCurrentProperties().IsImmuneToDaze || _target.getSkills().hasSkill("effects.dazed"))
			return false;

		local effect = ::new("scripts/skills/effects/dazed_effect");
		_target.getSkills().add(effect);
		effect.setTurns(_turns);

		if (!_user.isHiddenToPlayer() && _target.isPlacedOnMap() && _target.getTile().IsVisibleForPlayer)
		{
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " leaves " + ::Const.UI.getColorizedEntityName(_target) + " dazed");
		}
		return true;
	}

	// Adds stacks of a battle-long stacking effect (Crushed / Winded) to _target
	function addStacks( _target, _script, _id, _stacks, _maxStacks )
	{
		local effect = _target.getSkills().getSkillByID(_id);
		if (effect == null)
		{
			effect = ::new(_script);
			_target.getSkills().add(effect);
		}
		local before = effect.m.Stacks;
		effect.addStacks(_stacks, _maxStacks);
		_target.getSkills().update();

		// Flash the effect's icon over the target when a stack was actually added
		// (sprite = IconMini without "_mini", e.g. nwm_crushed; brushes/nwm_icons.brush)
		if (effect.m.Stacks > before && _target.isPlacedOnMap())
			effect.spawnIcon(effect.m.IconMini.slice(0, -5), _target.getTile());
	}

	// Called by the stun skills whenever they stun a target with a mace
	function onStun( _user, _target, _skill )
	{
		if (!this.isMaceAttack(_skill))
			return;

		local twoHanded = this.isTwoHanded(_skill);

		// T2, two-handed: shockwave - dazes 1 random enemy adjacent to the stunned target.
		// Only enemies that can actually be dazed are candidates (not immune, not already dazed).
		if (twoHanded && _user.getSkills().hasSkill("perk.rf_concussive_strikes") && _target.isPlacedOnMap())
		{
			local candidates = [];
			local tile = _target.getTile();
			for (local i = 0; i < 6; i++)
			{
				if (!tile.hasNextTile(i))
					continue;
				local next = tile.getNextTile(i);
				if (!next.IsOccupiedByActor)
					continue;
				local other = next.getEntity();
				if (other.getID() != _user.getID() && other.isAlive() && !other.isAlliedWith(_user) && !other.getCurrentProperties().IsImmuneToDaze && !other.getSkills().hasSkill("effects.dazed"))
					candidates.push(other);
			}
			if (candidates.len() != 0)
				this.applyDaze(_user, ::MSU.Array.rand(candidates), this.ConcussiveShockwaveDazeTurns);
		}

		// T4, one-handed: guard up after stunning
		if (!twoHanded)
		{
			local mastery = _user.getSkills().getSkillByID("perk.mastery.mace");
			if (mastery != null)
			{
				mastery.m.NWM_IsGuardActive = true;
				_user.getSkills().update();

				// Flash the Mace Mastery icon over the character (brushes/nwm_icons.brush) and log it
				if (_user.isPlacedOnMap())
					mastery.spawnIcon("nwm_mace_mastery", _user.getTile());
				if (!_user.isHiddenToPlayer())
					::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " presses the advantage: " + ::MSU.Text.colorPositive("+" + this.MasteryGuardMeleeDefense) + " Melee Defense");
			}
		}
	}

	// ---- AP discount (T2 Concussive Strikes, one-handed): Bash and Knock Out cost 1 AP less against a controlled target.
	// The game fixes a skill's AP cost before a target is chosen, so the discount works through a "cost target"
	// stored on the skill (m.NWM_CostTarget) that getActionPointCost() looks at:
	//   1. Charge:    while use() runs, the cost target is the attacked entity -> the AP actually paid is discounted.
	//   2. Preview:   while hovering, the cost target is the hovered entity -> the AP bar preview shows the discount.
	//   3. Selection: with only enough AP for the discounted cost, the skill still counts as affordable if a
	//                 controlled enemy is in reach, and then only controlled enemies are valid targets.

	// Whether the discount applies to _skill used by its owner against _target
	function isDiscountTarget( _skill, _target )
	{
		if (_target == null || !::MSU.isKindOf(_target, "actor") || !_target.isAlive())
			return false;
		if (!this.isMaceAttack(_skill) || this.isTwoHanded(_skill))
			return false;

		local actor = _skill.getContainer().getActor();
		return actor.getSkills().hasSkill("perk.rf_concussive_strikes") && !_target.isAlliedWith(actor) && this.isControlled(_target);
	}

	// AP cost of _skill without any cost target (the normal, undiscounted cost)
	function getFullCost( _skill )
	{
		local saved = _skill.m.NWM_CostTarget;
		_skill.m.NWM_CostTarget = null;
		local cost = _skill.getActionPointCost();
		_skill.m.NWM_CostTarget = saved;
		return cost;
	}

	// Whether a controlled enemy is in reach of _skill (used for part 3)
	function hasDiscountTargetInReach( _skill )
	{
		local actor = _skill.getContainer().getActor();
		if (!actor.isPlacedOnMap())
			return false;

		local tile = actor.getTile();
		for (local i = 0; i < 6; i++)
		{
			if (!tile.hasNextTile(i))
				continue;
			local next = tile.getNextTile(i);
			if (next.IsOccupiedByActor && this.isDiscountTarget(_skill, next.getEntity()) && _skill.onVerifyTarget(tile, next))
				return true;
		}
		return false;
	}

	// Pushes the AP/Fatigue preview of _skill to the turn sequence bar (only for the active, player-controlled entity)
	function updateCostPreview( _skill )
	{
		local actor = _skill.getContainer().getActor();
		if (!actor.isPlayerControlled() || !::Tactical.TurnSequenceBar.isActiveEntity(actor))
			return;

		local cost = _skill.getActionPointCost();
		if (cost == _skill.m.NWM_PreviewCost)
			return;	// the game calls the hover callback every frame; only update when the cost changes

		_skill.m.NWM_PreviewCost = cost;
		::Tactical.TurnSequenceBar.setActiveEntityCostsPreview({
			ActionPoints = cost,
			Fatigue = _skill.getFatigueCost(),
			SkillID = _skill.getID()
		});
	}

	function hookDiscountSkill( _script )
	{
		::NWM.HooksMod.hook(_script, function(q) {
			q.m.NWM_CostTarget <- null;		// entity the current cost is calculated for (see above)
			q.m.NWM_PreviewCost <- -1;		// last AP cost pushed to the preview bar

			q.getActionPointCost = @(__original) { function getActionPointCost()
			{
				local cost = __original();
				if (cost > 0 && this.m.NWM_CostTarget != null && ::NWM.Mace.isDiscountTarget(this, this.m.NWM_CostTarget))
					cost = ::Math.max(0, cost - ::NWM.Mace.ConcussiveControlledAPDiscount);
				return cost;
			}}.getActionPointCost;

			// 1. Charge
			q.use = @(__original) { function use( _targetTile, _forFree = false )
			{
				this.m.NWM_CostTarget = _targetTile != null && _targetTile.IsOccupiedByActor ? _targetTile.getEntity() : null;
				local ret = __original(_targetTile, _forFree);
				this.m.NWM_CostTarget = null;
				this.m.NWM_PreviewCost = -1;
				return ret;
			}}.use;

			// 2. Preview while hovering
			q.onTargetSelected = @(__original) { function onTargetSelected( _targetTile )
			{
				__original(_targetTile);
				this.m.NWM_CostTarget = _targetTile.IsOccupiedByActor ? _targetTile.getEntity() : null;
				::NWM.Mace.updateCostPreview(this);
			}}.onTargetSelected;

			q.onTargetDeselected = @(__original) { function onTargetDeselected()
			{
				__original();
				this.m.NWM_CostTarget = null;
				::NWM.Mace.updateCostPreview(this);
				this.m.NWM_PreviewCost = -1;
			}}.onTargetDeselected;

			// 3. Selection with only enough AP for the discounted cost
			q.isAffordable = @(__original) { function isAffordable()
			{
				if (__original())
					return true;
				if (this.m.NWM_CostTarget != null)
					return false;	// a specific target was already considered by __original

				local actor = this.getContainer().getActor();
				local cost = ::Math.max(0, this.getActionPointCost() - ::NWM.Mace.ConcussiveControlledAPDiscount);
				return cost + actor.getCurrentProperties().AdditionalActionPointCost <= actor.getActionPoints()
					&& this.getFatigueCost() + actor.getFatigue() <= actor.getFatigueMax()
					&& ::NWM.Mace.hasDiscountTargetInReach(this);
			}}.isAffordable;

			// When only the discounted cost is affordable, only controlled enemies are valid targets
			q.onVerifyTarget = @(__original) { function onVerifyTarget( _originTile, _targetTile )
			{
				if (!__original(_originTile, _targetTile))
					return false;

				local actor = this.getContainer().getActor();
				if (::NWM.Mace.getFullCost(this) + actor.getCurrentProperties().AdditionalActionPointCost <= actor.getActionPoints())
					return true;

				return _targetTile.IsOccupiedByActor && ::NWM.Mace.isDiscountTarget(this, _targetTile.getEntity());
			}}.onVerifyTarget;

			q.onTurnEnd = @(__original) { function onTurnEnd()
			{
				__original();
				this.m.NWM_CostTarget = null;
				this.m.NWM_PreviewCost = -1;
			}}.onTurnEnd;
		});
	}

	// ---- Hooks the three stun skills so the perks above can react to a stun (::NWM.Mace.onStun).
	// Copy of vanilla onUse: attack, then stun on a hit - 100% with Mace Mastery, otherwise the skill's
	// StunChance (75%). Strike Down stuns for 2 turns. Vanilla's tooltip already shows the right chance.
	function hookStunSkill( _script, _stunTurns )
	{
		::NWM.HooksMod.hook(_script, function(q) {
			q.onUse = @() { function onUse( _user, _targetTile )
			{
				local target = _targetTile.getEntity();
				this.spawnAttackEffect(_targetTile, ::Const.Tactical.AttackEffectBash);
				local success = this.attackEntity(_user, target);

				if (!_user.isAlive() || _user.isDying())
					return success;

				if (success && target != null && target.isAlive() && !target.isDying())
				{
					local stuns = _user.getCurrentProperties().IsSpecializedInMaces || ::Math.rand(1, 100) <= this.m.StunChance;
					if (stuns && !target.getCurrentProperties().IsImmuneToStun && !target.getSkills().hasSkill("effects.stunned"))
					{
						local stun = ::new("scripts/skills/effects/stunned_effect");
						target.getSkills().add(stun);
						if (_stunTurns > 1)
							stun.setTurns(_stunTurns);

						if (!_user.isHiddenToPlayer() && _targetTile.IsVisibleForPlayer)
						{
							::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " has stunned " + ::Const.UI.getColorizedEntityName(target) + (_stunTurns > 1 ? " for two turns" : " for one turn"));
						}

						if (("IsFromLute" in this.m) && this.m.IsFromLute && _user.isPlayerControlled())
							this.updateAchievement("LuteStun", 1, 1);

						::NWM.Mace.onStun(_user, target, this);
					}
				}

				return success;
			}}.onUse;
		});
	}
};
