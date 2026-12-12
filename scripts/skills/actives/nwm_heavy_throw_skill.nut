// Heavy Throw - from the Heavy Hand perk (see nwm/throwing/throwing_helpers.nut).
// A javelin or axe throw put behind the whole body: the weapon's own throw (accuracy, range, projectile, sounds,
// ammo, armor penetration) for more AP and Fatigue, with extra armor penetration and a knockback on hit.
// Everything weapon-specific is copied from the weapon's own throw skill in onAfterUpdate, and its hit chance
// modifiers are applied by calling that skill's onAnySkillUsed, so Reforged's changes to the throws carry over.
// ("base" is a reserved word in Squirrel, hence m.Base / baseSkill.)
this.nwm_heavy_throw_skill <- ::inherit("scripts/skills/skill", {
	m = {
		Base = null,	// weak reference to the weapon's own throw skill
		// Read by MSU's ranged tooltip and hit factors (every vanilla ranged skill has them); copied from the base.
		// The hit chance itself comes from the base's onAnySkillUsed.
		AdditionalAccuracy = 0,
		AdditionalHitChance = 0,
		// Throwing spears have no ammo: the spear is thrown away once the throw has resolved (hit or miss), so that the
		// skill is still there for the knockback
		IsDiscardPending = false
	},
	function create()
	{
		this.m.ID = "actives.nwm_heavy_throw";
		this.m.Name = "Heavy Throw";
		this.m.Description = "Put your whole body behind the throw. Slower and more tiring, but it punches through armor and can send the target reeling back. Cannot be used while engaged in melee.";
		this.m.KilledString = "Impaled";
		this.m.Icon = "skills/nwm_heavy_throw_skill.png";
		this.m.IconDisabled = "skills/nwm_heavy_throw_skill_sw.png";
		this.m.Overlay = "active_43";
		this.m.SoundOnUse = [
			"sounds/combat/javelin_throw_01.wav",
			"sounds/combat/javelin_throw_02.wav",
			"sounds/combat/javelin_throw_03.wav"
		];
		this.m.SoundOnHit = [
			"sounds/combat/javelin_hit_01.wav",
			"sounds/combat/javelin_hit_03.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.OffensiveTargeted + 1;
		this.m.Delay = 0;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = true;
		this.m.IsStacking = false;
		this.m.IsAttack = true;
		this.m.IsRanged = true;
		this.m.IsIgnoredAsAOO = true;
		this.m.IsShowingProjectile = true;
		this.m.IsWeaponSkill = true;
		this.m.IsDoingForwardMove = false;
		this.m.InjuriesOnBody = ::Const.Injury.PiercingBody;
		this.m.InjuriesOnHead = ::Const.Injury.PiercingHead;
		this.m.DirectDamageMult = 0.45;
		this.m.ActionPointCost = ::NWM.Throwing.HeavyThrowAP;
		this.m.FatigueCost = ::NWM.Throwing.HeavyThrowFatigue;
		this.m.MinRange = 2;
		this.m.MaxRange = 4;
		this.m.MaxLevelDifference = 4;
		this.m.ProjectileType = ::Const.ProjectileType.Javelin;
	}

	function getBase()
	{
		// The real skill, not the weak reference: the throw's own onAnySkillUsed only applies its accuracy when
		// `_skill == this`, which is false if it is handed the reference instead of itself
		return ::MSU.isNull(this.m.Base) ? null : this.m.Base.get();
	}

	function isHidden()
	{
		return this.getBase() == null || this.skill.isHidden();
	}

	function getTooltip()
	{
		local ret = this.getRangedTooltip(this.skill.getDefaultTooltip());

		ret.push({
			id = 20,
			type = "text",
			icon = "ui/icons/direct_damage.png",
			text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+" + ::Math.round(::NWM.Throwing.HeavyThrowDirectDamageAdd * 100) + "%") + " damage ignores armor")
		});

		ret.push({
			id = 21,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString("On a hit, may knock the target back " + ::MSU.Text.colorPositive(1) + " tile. Chance: " + ::MSU.Text.colorPositive(::NWM.Throwing.HeavyThrowKnockbackMeleeMult + "x") + " your [Melee Skill|Concept.MeleeSkill] minus the target\'s [Ranged Defense|Concept.RangeDefense]")
		});

		ret.push({
			id = 22,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString("If it does, may knock it back " + ::MSU.Text.colorPositive(1) + " more tile. Chance: " + ::MSU.Text.colorPositive(::NWM.Throwing.HeavyThrowSecondKnockbackMeleeMult + "x") + " your [Melee Skill|Concept.MeleeSkill] minus the target\'s [Ranged Defense|Concept.RangeDefense]")
		});

		ret.push({
			id = 25,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString("If there is no room to knock the target back, it is [dazed|Skill+dazed_effect] instead, and an enemy blocking the way is [staggered|Skill+staggered_effect]")
		});

		local ammo = this.getAmmo();
		if (this.isSingleThrow())
		{
			ret.push({
				id = 23,
				type = "text",
				icon = "ui/icons/special.png",
				text = "The weapon is thrown away"
			});
		}
		else ret.push(ammo > 0 ? {
			id = 23,
			type = "text",
			icon = "ui/icons/ammo.png",
			text = "Has " + ::MSU.Text.colorPositive(ammo) + " throws left"
		} : {
			id = 23,
			type = "text",
			icon = "ui/tooltips/warning.png",
			text = ::MSU.Text.colorNegative("Nothing left to throw")
		});

		if (::Tactical.isActive() && this.getContainer().getActor().isEngagedInMelee())
		{
			ret.push({
				id = 24,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Cannot be used because this character is [engaged|Concept.ZoneOfControl] in melee"))
			});
		}

		return ret;
	}

	function isUsable()
	{
		if (this.getBase() == null)
			return false;
		return !::Tactical.isActive() || this.skill.isUsable() && this.getAmmo() > 0 && !this.getContainer().getActor().isEngagedInMelee();
	}

	// A throwing weapon without ammo (the throwing spear): one throw, then it is gone
	function isSingleThrow()
	{
		local item = this.getContainer().getActor().getMainhandItem();
		return item != null && item.getAmmoMax() == 0;
	}

	function getAmmo()
	{
		local item = this.getContainer().getActor().getMainhandItem();
		if (item == null)
			return 0;
		return item.getAmmoMax() == 0 ? 1 : item.getAmmo();
	}

	function consumeAmmo()
	{
		local item = this.getContainer().getActor().getMainhandItem();
		if (item == null)
			return;
		if (item.getAmmoMax() == 0)
			this.m.IsDiscardPending = true;
		else
			item.consumeAmmo();
	}

	// Throws the spear away (see IsDiscardPending). Scheduled, so it happens after the hit callbacks are done.
	function discardIfPending()
	{
		if (!this.m.IsDiscardPending)
			return;
		this.m.IsDiscardPending = false;

		local actor = this.getContainer().getActor();
		local item = actor.getMainhandItem();
		if (item == null || item.getAmmoMax() != 0)
			return;
		local instanceID = item.getInstanceID();
		::Time.scheduleEvent(::TimeUnit.Virtual, 1, function( _actor ) {
			if (!_actor.isAlive())
				return;
			local weapon = _actor.getMainhandItem();
			if (weapon != null && weapon.getInstanceID() == instanceID)
				_actor.getItems().unequip(weapon);
		}, actor);
	}

	function onTargetMissed( _skill, _targetEntity )
	{
		if (_skill == this)
			this.discardIfPending();
	}

	// Safety nets: never keep a thrown spear in hand
	function onTurnEnd()
	{
		this.discardIfPending();
	}

	function onWaitTurn()
	{
		this.discardIfPending();
	}

	// Copy everything weapon-specific from the weapon's own throw
	function onAfterUpdate( _properties )
	{
		local baseSkill = ::NWM.Throwing.getBaseThrow(this.getItem());
		this.m.Base = baseSkill == null ? null : ::MSU.asWeakTableRef(baseSkill);
		if (baseSkill == null)
			return;

		// Incremental, like Modular Vanilla's version of the throws, so other Fatigue modifiers are kept
		if (_properties.IsSpecializedInThrowing)
			this.m.FatigueCostMult *= ::Const.Combat.WeaponSpecFatigueMult;
		this.m.MinRange = baseSkill.m.MinRange;
		this.m.MaxRange = baseSkill.m.MaxRange;
		this.m.MaxLevelDifference = baseSkill.m.MaxLevelDifference;
		this.m.DirectDamageMult = baseSkill.m.DirectDamageMult;
		this.m.ProjectileType = baseSkill.m.ProjectileType;
		this.m.InjuriesOnBody = baseSkill.m.InjuriesOnBody;
		this.m.InjuriesOnHead = baseSkill.m.InjuriesOnHead;
		this.m.KilledString = baseSkill.m.KilledString;
		this.m.SoundOnUse = baseSkill.m.SoundOnUse;
		this.m.SoundOnHit = baseSkill.m.SoundOnHit;
		this.m.Overlay = baseSkill.m.Overlay;
		this.m.MaxRangeBonus = baseSkill.m.MaxRangeBonus;
		this.m.AdditionalAccuracy = "AdditionalAccuracy" in baseSkill.m ? baseSkill.m.AdditionalAccuracy : 0;
		this.m.AdditionalHitChance = "AdditionalHitChance" in baseSkill.m ? baseSkill.m.AdditionalHitChance : 0;
	}

	function onUse( _user, _targetTile )
	{
		local ret = this.attackEntity(_user, _targetTile.getEntity());
		this.consumeAmmo();

		local baseSkill = this.getBase();
		if (!ret && baseSkill != null && "SoundOnMissTarget" in baseSkill.m && baseSkill.m.SoundOnMissTarget.len() != 0)
			::Sound.play(::MSU.Array.rand(baseSkill.m.SoundOnMissTarget), ::Const.Sound.Volume.Skill, _targetTile.getEntity().getPos());

		return ret;
	}

	function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (_skill != this)
			return;

		// The weapon's own accuracy and range penalty, exactly as its throw applies them
		local baseSkill = this.getBase();
		if (baseSkill != null)
			baseSkill.onAnySkillUsed(baseSkill, _targetEntity, _properties);

		_properties.DamageDirectAdd += ::NWM.Throwing.HeavyThrowDirectDamageAdd;

		// Hidden: Strong brothers throw harder (no tooltip, see StrongDamageMult)
		if (::NWM.Throwing.isStrong(this.getContainer().getActor()))
			_properties.DamageTotalMult *= ::NWM.Throwing.StrongDamageMult;
	}

	// ---- Knockback on hit (vanilla Knock Back: same tile search, immunities and fall damage)
	// A knockback that is rolled but finds every tile behind the target blocked (on the 1st or the 2nd push) Dazes the
	// target instead, and Staggers one enemy of the thrower standing on those tiles: the one straight behind the target,
	// else a random one of the two diagonal tiles.

	function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		if (_skill != this)
			return;
		this.discardIfPending();	// throwing spear: gone after the throw (scheduled, so the knockback below still runs)
		if (!_targetEntity.isAlive() || _targetEntity.isDying())
			return;

		local user = this.getContainer().getActor();
		local props = _targetEntity.getCurrentProperties();
		if (props.IsImmuneToKnockBackAndGrab || props.IsRooted)
			return;

		if (::Math.rand(1, 100) > ::NWM.Throwing.getKnockbackChance(user, _targetEntity, ::NWM.Throwing.HeavyThrowKnockbackMeleeMult))
			return;

		local targetTile = _targetEntity.getTile();
		local knockToTile = this.findTileToKnockBackTo(user.getTile(), targetTile);
		if (knockToTile == null)
		{
			this.onKnockbackBlocked(user, _targetEntity, targetTile);
			return;
		}

		// Damage on landing: fall damage per step, as vanilla Knock Back counts it (plus the hidden slam below)
		local damage = ::Math.max(0, ::Math.abs(knockToTile.Level - targetTile.Level) - 1) * ::Const.Combat.FallingDamage;

		// Second knockback: a smaller chance to be driven back one more tile. Both steps are worked out first and the
		// target is moved once, so the two pushes do not fight over the same animation.
		local tiles = 1;
		if (::Math.rand(1, 100) <= ::NWM.Throwing.getKnockbackChance(user, _targetEntity, ::NWM.Throwing.HeavyThrowSecondKnockbackMeleeMult))
		{
			// Along the line of the throw (thrower to where the target stood), not a new line from the bent position
			local secondTile = this.findTileToKnockBackTo(user.getTile(), knockToTile, targetTile);
			if (secondTile != null)
			{
				damage += ::Math.max(0, ::Math.abs(secondTile.Level - knockToTile.Level) - 1) * ::Const.Combat.FallingDamage;
				knockToTile = secondTile;
				tiles = 2;
				// Hidden slam (see HeavyThrowSlamDamagePct): a share of the hit again on landing, ignoring armor
				damage += ::Math.round(::NWM.Throwing.HeavyThrowSlamDamagePct * (_damageInflictedHitpoints + _damageInflictedArmor));
			}
			else
			{
				// Driven into whatever stands behind its new tile
				this.onKnockbackBlocked(user, _targetEntity, knockToTile, targetTile);
			}
		}

		if (!user.isHiddenToPlayer() && (targetTile.IsVisibleForPlayer || knockToTile.IsVisibleForPlayer))
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(user) + "'s heavy throw knocks " + ::Const.UI.getColorizedEntityName(_targetEntity) + " back" + (tiles == 2 ? " two tiles" : ""));

		local skills = _targetEntity.getSkills();
		skills.removeByID("effects.shieldwall");
		skills.removeByID("effects.spearwall");
		skills.removeByID("effects.riposte");

		_targetEntity.setCurrentMovementType(::Const.Tactical.MovementType.Involuntary);
		if (damage == 0)
		{
			::Tactical.getNavigator().teleport(_targetEntity, knockToTile, null, null, true);
		}
		else
		{
			local tag = {
				Attacker = user,
				Skill = this,
				HitInfo = clone ::Const.Tactical.HitInfo
			};
			tag.HitInfo.DamageRegular = damage;
			tag.HitInfo.DamageFatigue = ::Const.Combat.FatigueReceivedPerHit;
			tag.HitInfo.DamageDirect = 1.0;
			tag.HitInfo.BodyPart = ::Const.BodyPart.Body;
			tag.HitInfo.BodyDamageMult = 1.0;
			tag.HitInfo.FatalityChanceMult = 1.0;
			::Tactical.getNavigator().teleport(_targetEntity, knockToTile, this.onKnockedDown, tag, true);
		}
	}

	function onKnockedDown( _entity, _tag )
	{
		if (_tag.HitInfo.DamageRegular != 0)
			_entity.onDamageReceived(_tag.Attacker, _tag.Skill, _tag.HitInfo);
	}

	// The step to the neighbour in each direction (N, NE, SE, S, SW, NW, as getNextTile numbers them), as [a, b] for
	// the point (a, sqrt(3) b), with neighbouring tile centres sqrt(3) apart: every step has a^2 + 3 b^2 = 3.
	// The sqrt(3) is kept out of the numbers; the products below put the 3 back in, so no square roots are needed.
	HexSteps = [[0.0, 1.0], [1.5, 0.5], [1.5, -0.5], [0.0, -1.0], [-1.5, -0.5], [-1.5, 0.5]],

	// Where _to lies seen from _from, as [a, b] (see HexSteps): the sum of the steps of a path between them, which is
	// the same for any path. Walks the game's own directions, so it needs no knowledge of how tiles are numbered.
	// Null if the walk does not arrive (it always should; the distance only goes down).
	function getHexOffset( _from, _to )
	{
		local a = 0.0, b = 0.0;
		local tile = _from;
		local left = _from.getDistanceTo(_to);
		while (left > 0)
		{
			local d = tile.getDirectionTo(_to);
			if (!tile.hasNextTile(d))
				return null;
			local next = tile.getNextTile(d);
			local nextLeft = next.getDistanceTo(_to);
			if (nextLeft >= left)
				return null;
			a += this.HexSteps[d][0];
			b += this.HexSteps[d][1];
			tile = next;
			left = nextLeft;
		}
		return [a, b];
	}

	// The tiles a knockback from _fromTile can go to, best first. The push follows the line of the throw, from the
	// thrower (_userTile) through _lineTile (where the target stood when hit; by default _fromTile):
	// - only the neighbours of _fromTile whose step is at most 60 degrees off that line (never sideways or back);
	//   on a hex map that is the tile straight behind, or the two tiles closest to the line when it runs between them
	// - the step closest in angle to the line first; on a tie, the tile nearest the line
	// Tiles off the map are left out.
	function getKnockbackTiles( _userTile, _fromTile, _lineTile = null )
	{
		if (_lineTile == null)
			_lineTile = _fromTile;
		local line = this.getHexOffset(_userTile, _lineTile);
		local from = this.getHexOffset(_userTile, _fromTile);
		if (line == null || from == null)
			return [];
		local lineLen2 = line[0] * line[0] + 3 * line[1] * line[1];
		if (lineLen2 <= 0)
			return [];

		local candidates = [];
		for (local d = 0; d < 6; d++)
		{
			if (!_fromTile.hasNextTile(d))
				continue;
			local step = this.HexSteps[d];
			local dot = step[0] * line[0] + 3 * step[1] * line[1];
			// cos(angle) >= 0.5, i.e. at most 60 degrees off (every step has length^2 3; a little room for rounding)
			if (dot <= 0 || 4 * dot * dot < 0.99 * 3 * lineLen2)
				continue;
			// Distance of the tile from the line, up to a constant factor (only compared with each other)
			local offA = from[0] + step[0], offB = from[1] + step[1];
			local off = offA * line[1] - offB * line[0];
			candidates.push({ Tile = _fromTile.getNextTile(d), Dot = dot, Off = off < 0 ? -off : off });
		}

		// All neighbours are equally far, so the larger dot product is the smaller angle
		candidates.sort(function( _a, _b ) {
			if (_a.Dot > _b.Dot + 0.001) return -1;
			if (_b.Dot > _a.Dot + 0.001) return 1;
			if (_a.Off < _b.Off - 0.001) return -1;
			if (_b.Off < _a.Off - 0.001) return 1;
			return 0;
		});

		local ret = [];
		foreach (c in candidates)
			ret.push(c.Tile);
		return ret;
	}

	function findTileToKnockBackTo( _userTile, _fromTile, _lineTile = null )
	{
		foreach (tile in this.getKnockbackTiles(_userTile, _fromTile, _lineTile))
		{
			if (tile.IsEmpty && tile.Level - _fromTile.Level <= 1)
				return tile;
		}
		return null;
	}

	// The knockback was rolled but every tile behind _fromTile is blocked: the target is Dazed, and one enemy of the
	// thrower on those tiles is Staggered (the best-aligned one first, else a random one of the others)
	function onKnockbackBlocked( _user, _target, _fromTile, _lineTile = null )
	{
		local visible = !_user.isHiddenToPlayer() && _fromTile.IsVisibleForPlayer;

		if (!_target.getCurrentProperties().IsImmuneToDaze)
		{
			_target.getSkills().add(::new("scripts/skills/effects/dazed_effect"));
			if (visible && _target.getSkills().hasSkill("effects.dazed"))
				::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_target) + " is slammed against what stands behind and is dazed");
		}

		local tiles = this.getKnockbackTiles(_user.getTile(), _fromTile, _lineTile);
		local blockers = [];
		foreach (i, tile in tiles)
		{
			if (!tile.IsOccupiedByActor)
				continue;
			local other = tile.getEntity();
			if (other == null || other.getID() == _target.getID() || !other.isAlive() || other.isDying() || other.isAlliedWith(_user))
				continue;
			// The tile best in line behind the target is always the one hit
			if (i == 0)
			{
				blockers = [other];
				break;
			}
			blockers.push(other);
		}
		if (blockers.len() == 0)
			return;

		local hit = ::MSU.Array.rand(blockers);
		hit.getSkills().add(::new("scripts/skills/effects/staggered_effect"));
		if (visible && hit.getSkills().hasSkill("effects.staggered"))
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_target) + " crashes into " + ::Const.UI.getColorizedEntityName(hit) + ", who is staggered");
	}
});
