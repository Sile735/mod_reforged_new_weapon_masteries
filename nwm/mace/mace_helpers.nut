// =====================================================================================================
// Mace rework - shared rules and numbers
// =====================================================================================================
// Design: every perk has a shared core plus a one-handed rider (tempo) and a two-handed rider (impact).
//
//  T2 Concussive Strikes - control:  head hits stun controlled targets.
//                                    1H: attacks on controlled targets cost 1 AP less (see "AP discount" below),
//                                        and hits on them refund 25% of the skill's Fatigue cost.
//                                    2H: stuns from Strike Down / Knock Over and kills on adjacent enemies daze
//                                    the enemies next to the target (closest one always, others on a failed
//                                    Resolve check).
//  T4 Mace Mastery       - focus:    vanilla/Reforged (25% less Fatigue, Bear Down, 100% stun).
//                                    1H: +10 Melee Defense until your next turn after stunning.
//                                    2H: hits always daze the target.
//  T7 Bone Breaker       - payoff:   every hit adds Crushed (-Melee Skill, -Initiative, whole battle).
//                                    Up to 5 Crushed stacks with any mace.
//                                    1H: every hit also adds Winded (-Fatigue Recovery).
//                                    2H: a head hit adds 3 Crushed stacks at once, +15% armor ignore vs controlled.
//
// "Controlled" = any effect in ::NWM.ControlEffects (nwm/controlled.nut).
// =====================================================================================================

::NWM.Mace <- {
	// ---- Numbers (all tunable here)
	MasteryGuardMeleeDefense = 10,		// 1H: Melee Defense until your next turn after stunning
	MasteryDazeTurns = 1,				// 2H: every hit dazes the target for this many turns
	ConcussiveStunTurns = 1,			// head hits on a controlled target stun for this many turns
	ConcussiveControlledAPDiscount = 1,	// 1H: Bash / Knock Out cost this much less against a controlled target
	ConcussiveControlledFatigueRefund = 0.25,	// 1H: share of the skill's Fatigue cost refunded on a hit against one
	ConcussiveShockwaveDazeTurns = 1,	// 2H: shockwave daze when stunning or killing in melee range
	ConcussiveShockwaveResolveMult = 0.25,	// 2H: share of the user's Resolve that everyone but the closest enemy gets as a penalty to the check
	CrushedMaxStacks = 5,				// Bone Breaker: maximum Crushed stacks, one- and two-handed alike
	CrushedHeadHitStacks2H = 3,			// 2H: Crushed stacks a hit to the head applies at once (other hits: 1)
	WindedMaxStacks = 5,				// 1H Bone Breaker
	BoneBreakerArmorIgnore = 0.15,		// 2H: additional damage ignoring armor vs controlled targets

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

	function canStun( _target )
	{
		return _target.isAlive() && !_target.getCurrentProperties().IsImmuneToStun && !_target.getSkills().hasSkill("effects.stunned");
	}

	// Stuns _target for _turns. Returns true if it is stunned now (some enemies can shake it off).
	function applyStun( _user, _target, _turns )
	{
		if (!this.canStun(_target))
			return false;

		local effect = ::new("scripts/skills/effects/stunned_effect");
		_target.getSkills().add(effect);
		if (effect.isGarbage())
			return false;
		if (_turns > 1)
			effect.setTurns(_turns);

		if (!_user.isHiddenToPlayer() && _target.isPlacedOnMap() && _target.getTile().IsVisibleForPlayer)
		{
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " has stunned " + ::Const.UI.getColorizedEntityName(_target) + (_turns > 1 ? " for two turns" : " for one turn"));
		}
		return true;
	}

	// Enemies of _user adjacent to _tile that can actually be dazed (not immune, not already dazed)
	function getDazeTargets( _user, _tile )
	{
		local ret = [];
		for (local i = 0; i < 6; i++)
		{
			if (!_tile.hasNextTile(i))
				continue;
			local next = _tile.getNextTile(i);
			if (!next.IsOccupiedByActor)
				continue;
			local other = next.getEntity();
			if (other.getID() != _user.getID() && other.isAlive() && !other.isAlliedWith(_user) && !other.getCurrentProperties().IsImmuneToDaze && !other.getSkills().hasSkill("effects.dazed"))
				ret.push(other);
		}
		return ret;
	}

	// T2, two-handed: dazes the enemy adjacent to _tile that is closest to _user (random among equally close ones).
	// All other enemies adjacent to _tile roll a Resolve check (no effect on morale) with a penalty of 25% of _user's
	// Resolve (ConcussiveShockwaveResolveMult) and are dazed if they fail it.
	// Enemies without morale (most undead) always fail, as with every Resolve check of this kind (e.g. Rebuke).
	function shockwave( _user, _tile )
	{
		local targets = this.getDazeTargets(_user, _tile);
		if (targets.len() == 0)
			return;

		local userTile = _user.getTile();
		local closest = [];
		local minDistance = 99;
		foreach (enemy in targets)
		{
			local distance = enemy.getTile().getDistanceTo(userTile);
			if (distance < minDistance)
			{
				minDistance = distance;
				closest.clear();
			}
			if (distance == minDistance)
				closest.push(enemy);
		}

		local main = ::MSU.Array.rand(closest);
		this.applyDaze(_user, main, this.ConcussiveShockwaveDazeTurns);

		local penalty = ::Math.max(0, ::Math.floor(_user.getBravery() * this.ConcussiveShockwaveResolveMult));
		foreach (enemy in targets)
		{
			if (enemy.getID() == main.getID())
				continue;

			if (!enemy.checkMorale(0, -penalty))
				this.applyDaze(_user, enemy, this.ConcussiveShockwaveDazeTurns);
			else if (!enemy.isHiddenToPlayer())
				::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(enemy) + " withstands the shockwave");
		}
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

		// T2, two-handed: shockwave around the stunned target.
		// Only enemies that can actually be dazed are candidates (not immune, not already dazed).
		if (twoHanded && _user.getSkills().hasSkill("perk.rf_concussive_strikes") && _target.isPlacedOnMap())
		{
			this.shockwave(_user, _target.getTile());
		}

		if (!twoHanded)
			this.guardUp(_user);
	}

	// T4, one-handed: Melee Defense after stunning (does nothing without Mace Mastery)
	function guardUp( _user )
	{
		local mastery = _user.getSkills().getSkillByID("perk.mastery.mace");
		if (mastery == null)
			return;

		mastery.m.NWM_IsGuardActive = true;
		_user.getSkills().update();

		// Flash the Mace Mastery icon over the character (brushes/nwm_icons.brush) and log it
		if (_user.isPlacedOnMap())
			mastery.spawnIcon("nwm_mace_mastery", _user.getTile());
		if (!_user.isHiddenToPlayer())
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " presses the advantage: " + ::MSU.Text.colorPositive("+" + this.MasteryGuardMeleeDefense) + " Melee Defense");
	}

	// ---- AP discount (T2 Concussive Strikes, one-handed): Bash and Knock Out cost 1 AP less against a controlled target.
	// The cost depends on the target, so it runs through the shared target-dependent cost system (nwm/cost_target.nut);
	// the modifier is registered in hooks/skills/actives/mace_stun_skills.nut.

	// Whether the discount applies to _skill used by its owner against _target
	function isDiscountTarget( _skill, _target )
	{
		if (_target == null || !::MSU.isKindOf(_target, "actor") || !_target.isAlive())
			return false;
		if (!this.isMaceAttack(_skill) || this.isTwoHanded(_skill))
			return false;

		local actor = _skill.getContainer().getActor();
		return actor.getSkills().hasSkill("perk.rf_concussive_strikes") && !_target.isAlliedWith(actor) && ::NWM.isControlled(_target);
	}

	// ---- Hooks the three stun skills so the perks above can react to a stun (::NWM.Mace.onStun).
	// Copy of vanilla onUse: attack, then stun on a hit - 100% with Mace Mastery, otherwise the skill's
	// StunChance (75%), or 100% if Concussive Strikes guarantees it (head hit on a controlled target). Strike Down stuns for 2 turns. Vanilla's tooltip already shows the right chance.
	function hookStunSkill( _script, _stunTurns )
	{
		::NWM.HooksMod.hook(_script, function(q) {
			q.m.NWM_HasOwnStun <- true;

			q.onUse = @() { function onUse( _user, _targetTile )
			{
				local target = _targetTile.getEntity();
				local concussive = _user.getSkills().getSkillByID("perk.rf_concussive_strikes");
				if (concussive != null)
					concussive.m.NWM_GuaranteedStunID = null;
				this.spawnAttackEffect(_targetTile, ::Const.Tactical.AttackEffectBash);
				local success = this.attackEntity(_user, target);

				if (!_user.isAlive() || _user.isDying())
					return success;

				if (success && target != null && target.isAlive() && !target.isDying())
				{
					local stuns = _user.getCurrentProperties().IsSpecializedInMaces || (concussive != null && concussive.m.NWM_GuaranteedStunID == target.getID()) || ::Math.rand(1, 100) <= this.m.StunChance;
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
