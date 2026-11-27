// =====================================================================================================
// Mace rework - shared rules and numbers
// =====================================================================================================
// Design: every perk has a shared core plus a one-handed rider (tempo: cheap, precise, repeatable)
// and a two-handed rider (impact: area, big hits). Two-handed riders that only apply when attacking
// from 2 tiles away are "reach" riders, which in practice means the Polemace.
//
//  T2 Concussive Strikes - control:   head hits daze. 1H: primes a cheap, reliable Knock Out.
//                                     2H: stuns from Strike Down / Knock Over daze adjacent enemies.
//  T4 Mace Mastery       - focus:     stun skills 85% (instead of guaranteed), Bear Down.
//                                     1H: +10 Melee Defense after stunning. 2H: +15% armor ignore vs
//                                     controlled targets. Reach: Knock Over +10% stun chance from 2 tiles.
//  T7 Bone Breaker       - payoff:    every hit Crushes (-Melee Defense, -Initiative, whole battle).
//                                     1H: up to 5 stacks, also slows Fatigue recovery.
//                                     2H: guaranteed injury vs controlled targets, +20% damage vs stun-immune.
//                                     Reach: hits from 2 tiles add an extra stack.
// =====================================================================================================

::NWM.Mace <- {
	// ---- Numbers (all tunable here)
	MasteryStunBonus = 10,			// stun skills: 75% -> 85% with Mace Mastery
	MasteryReachStunBonus = 10,		// Knock Over from 2 tiles with Mace Mastery
	MasteryGuardMeleeDefense = 10,	// 1H: Melee Defense until your next turn after stunning
	MasteryArmorIgnore = 0.15,		// 2H: additional damage ignoring armor vs controlled targets
	ConcussiveDazeTurns = 1,		// head hits daze for this many turns
	ConcussivePrimedStunBonus = 15,	// 1H: Knock Out against a primed target
	ConcussivePrimedAPRefund = 1,	// 1H: Knock Out against a primed target refunds this much AP
	ConcussiveShockwaveDazeTurns = 1,	// 2H: dazes adjacent enemies when stunning
	CrushedMaxStacks1H = 5,
	CrushedMaxStacks2H = 3,
	CrushedReachExtraStacks = 1,	// hits from 2 tiles away
	BoneBreakerStunImmuneDamageMult = 1.2,	// 2H: damage vs stun-immune targets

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

	// The three skills whose stun chance is handled by this mod
	StunSkills = {
		"actives.knock_out": true,
		"actives.knock_over": true,
		"actives.strike_down": true
	},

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

	// Tile distance between two placed actors, or 0 if either is not on the map
	function getDistance( _a, _b )
	{
		if (_a == null || _b == null || !_a.isPlacedOnMap() || !_b.isPlacedOnMap())
			return 0;
		return _a.getTile().getDistanceTo(_b.getTile());
	}

	function isFromReach( _user, _target )
	{
		return this.getDistance(_user, _target) == 2;
	}

	// ---- Stun chance of Knock Out / Knock Over / Strike Down (replaces vanilla's "guaranteed with Mace Mastery")
	// _target may be null (tooltips): then only the bonuses that do not depend on the target are included
	function getStunChance( _skill, _user, _target = null )
	{
		local chance = _skill.m.StunChance;
		local hasMastery = _user.getCurrentProperties().IsSpecializedInMaces;

		if (hasMastery)
		{
			chance += this.MasteryStunBonus;
			if (_target != null && _skill.getID() == "actives.knock_over" && this.isFromReach(_user, _target))
				chance += this.MasteryReachStunBonus;
		}

		if (_target != null && _skill.getID() == "actives.knock_out" && this.isMaceAttack(_skill) && !this.isTwoHanded(_skill))
		{
			local concussive = _user.getSkills().getSkillByID("perk.rf_concussive_strikes");
			if (concussive != null && concussive.nwm_isPrimed(_target))
				chance += this.ConcussivePrimedStunBonus;
		}

		return ::Math.min(100, chance);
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

	// Adds _stacks of Crushed (see scripts/skills/effects/nwm_crushed_effect.nut)
	function applyCrushed( _target, _stacks, _maxStacks, _isWeakening )
	{
		local effect = _target.getSkills().getSkillByID("effects.nwm_crushed");
		if (effect == null)
		{
			effect = ::new("scripts/skills/effects/nwm_crushed_effect");
			_target.getSkills().add(effect);
		}
		effect.addStacks(_stacks, _maxStacks, _isWeakening);
		_target.getSkills().update();
	}

	// Called by the stun skills whenever they stun a target with a mace
	function onStun( _user, _target, _skill )
	{
		if (!this.isMaceAttack(_skill))
			return;

		local twoHanded = this.isTwoHanded(_skill);

		// T2, two-handed: shockwave - dazes the enemies adjacent to the stunned target
		if (twoHanded && _user.getSkills().hasSkill("perk.rf_concussive_strikes") && _target.isPlacedOnMap())
		{
			local tile = _target.getTile();
			for (local i = 0; i < 6; i++)
			{
				if (!tile.hasNextTile(i))
					continue;
				local next = tile.getNextTile(i);
				if (!next.IsOccupiedByActor)
					continue;
				local other = next.getEntity();
				if (other.getID() != _user.getID() && other.getID() != _target.getID() && !other.isAlliedWith(_user))
					this.applyDaze(_user, other, this.ConcussiveShockwaveDazeTurns);
			}
		}

		// T4, one-handed: guard up after stunning
		if (!twoHanded)
		{
			local mastery = _user.getSkills().getSkillByID("perk.mastery.mace");
			if (mastery != null)
			{
				mastery.m.NWM_IsGuardActive = true;
				_user.getSkills().update();
			}
		}
	}

	// ---- Hooks the three stun skills: rolls getStunChance instead of vanilla's guaranteed stun with Mace Mastery.
	// Copy of vanilla onUse otherwise (attack, then stun on a hit; Strike Down stuns for 2 turns).
	function hookStunSkill( _script, _stunTurns )
	{
		::NWM.HooksMod.hook(_script, function(q) {
			q.onUse = @() { function onUse( _user, _targetTile )
			{
				local target = _targetTile.getEntity();
				this.spawnAttackEffect(_targetTile, ::Const.Tactical.AttackEffectBash);

				// Decide bonuses before the attack (distance and priming may change by the hit)
				local stunChance = ::NWM.Mace.getStunChance(this, _user, target);
				local refundAP = 0;
				local concussive = _user.getSkills().getSkillByID("perk.rf_concussive_strikes");
				if (concussive != null && this.getID() == "actives.knock_out" && ::NWM.Mace.isMaceAttack(this) && !::NWM.Mace.isTwoHanded(this) && concussive.nwm_isPrimed(target))
				{
					concussive.nwm_consumePrimed(target);
					refundAP = ::NWM.Mace.ConcussivePrimedAPRefund;
				}

				local success = this.attackEntity(_user, target);

				if (refundAP > 0 && _user.isAlive())
					_user.setActionPoints(::Math.min(_user.getActionPointsMax(), _user.getActionPoints() + refundAP));

				if (!_user.isAlive() || _user.isDying())
					return success;

				if (success && target != null && target.isAlive() && !target.isDying())
				{
					if (::Math.rand(1, 100) <= stunChance && !target.getCurrentProperties().IsImmuneToStun && !target.getSkills().hasSkill("effects.stunned"))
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

			// Vanilla shows "100% chance to stun" with Mace Mastery; show the real chance instead
			q.getTooltip = @(__original) { function getTooltip()
			{
				local ret = __original();
				local chance = ::NWM.Mace.getStunChance(this, this.getContainer().getActor());
				foreach (entry in ret)
				{
					if (entry.id == 7 && ("text" in entry) && entry.text.find("chance to stun") != null)
						entry.text = "Has a " + ::MSU.Text.colorPositive(chance + "%") + " chance to stun on a hit";
				}
				return ret;
			}}.getTooltip;
		});
	}
};
