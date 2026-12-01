// Swift Stab - granted to Northern Daggers (the Estoc included) by the Swift Stabs perk
// (nwm/dagger/hooks/skills/perks/perk_rf_swift_stabs.nut). Without the perk, no weapon has it.
//
// Dash next to an enemy 2 tiles away, ignoring Zone of Control, and stab it. On a hit, dash back to the starting
// tile, again ignoring Zone of Control; on a miss you stay where you are. Only usable while no enemy is next to you,
// so after a miss it is blocked until you get free again.
//
// The dash works like vanilla Lunge (scripts/skills/actives/lunge_skill.nut):
//   - it is a teleport, so moving into the landing tile triggers no attacks of opportunity;
//   - enemies next to the landing tile that hit anyone entering their reach (Spearwall and similar) get their attack,
//     and if they hit, you are pushed back a tile and the stab does not happen.
// Swift Stab is its own skill, not a Stab: Dagger Mastery lowers its Fatigue but not its Action Points (only the
// Swift Stabs discount does, through the target-dependent cost system in nwm/cost_target.nut).
// The dash counts as movement for Ghostlike (::NWM.Dagger.onDashLanded).
this.nwm_swift_stab_skill <- ::inherit("scripts/skills/skill", {
	m = {
		// Played at the strike (the dash plays SoundOnUse); same idea as vanilla Lunge
		SoundOnAttack = [
			"sounds/combat/stab_01.wav",
			"sounds/combat/stab_02.wav",
			"sounds/combat/stab_03.wav"
		]
	},
	function create()
	{
		this.m.ID = "actives.nwm_swift_stab";
		this.m.Name = "Swift Stab";
		this.m.Description = "Slip inside their guard, strike, and be gone before they can answer.";
		this.m.KilledString = "Stabbed";
		this.m.Icon = "skills/nwm_swift_stab_skill.png";
		this.m.IconDisabled = "skills/nwm_swift_stab_skill_sw.png";
		this.m.Overlay = "active_03";	// vanilla Stab overlay
		this.m.SoundOnUse = [
			"sounds/combat/dlc2/lunge_move_01.wav",
			"sounds/combat/dlc2/lunge_move_02.wav",
			"sounds/combat/dlc2/lunge_move_03.wav",
			"sounds/combat/dlc2/lunge_move_04.wav"
		];
		this.m.SoundOnHitHitpoints = [
			"sounds/combat/stab_hit_01.wav",
			"sounds/combat/stab_hit_02.wav",
			"sounds/combat/stab_hit_03.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.OffensiveTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = true;
		this.m.IsStacking = false;
		this.m.IsAttack = true;
		this.m.IsIgnoredAsAOO = true;
		this.m.IsWeaponSkill = true;
		this.m.InjuriesOnBody = ::Const.Injury.PiercingBody;	// piercing damage, like Stab
		this.m.InjuriesOnHead = ::Const.Injury.PiercingHead;
		this.m.DirectDamageMult = 0.5;		// 50% of the damage ignores armor, for every Northern Dagger (Stab: 20%)
		// Numbers live here rather than in ::NWM.Dagger: skill scripts can be instantiated (e.g. for tooltips)
		// before the mod's helpers are loaded.
		this.m.ActionPointCost = 4;		// Dagger Mastery does not lower it; Swift Stabs does (to 3)
		this.m.FatigueCost = 20;		// Dagger Mastery: 25% less (15)
		this.m.MinRange = 2;
		this.m.MaxRange = 2;
	}

	function getTooltip()
	{
		local ret = this.getDefaultTooltip();
		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Moves next to the target, ignoring [Zone of Control|Concept.ZoneOfControl], then strikes")
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("On a hit, returns to its starting tile, ignoring [Zone of Control|Concept.ZoneOfControl]")
			}
		]);

		local dash = ::NWM.Dagger.getDashTooltip(this, 12);
		if (dash != null)
			ret.push(dash);

		local actor = this.getContainer().getActor();
		if (actor.isPlacedOnMap() && this.hasAdjacentEnemy(actor.getTile()))
		{
			ret.push({
				id = 20,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Cannot be used while an enemy is adjacent")
			});
		}

		if (actor.getCurrentProperties().IsRooted)
		{
			ret.push({
				id = 21,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Cannot be used while [Rooted|Concept.Rooted]"))
			});
		}

		return ret;
	}

	function addResources()
	{
		this.skill.addResources();
		foreach (r in this.m.SoundOnAttack)
		{
			::Tactical.addResource(r);
		}
	}

	// Dagger Mastery: 25% less Fatigue (but not 1 AP less, unlike Stab). The skill container resets the multiplier
	// before every update, so this is an incremental change like Modular Vanilla's dagger skills.
	function onAfterUpdate( _properties )
	{
		if (_properties.IsSpecializedInDaggers)
			this.m.FatigueCostMult *= ::Const.Combat.WeaponSpecFatigueMult;
	}

	function isUsable()
	{
		if (!this.skill.isUsable())
			return false;

		local actor = this.getContainer().getActor();
		if (actor.getCurrentProperties().IsRooted)
			return false;
		return !actor.isPlacedOnMap() || !this.hasAdjacentEnemy(actor.getTile());
	}

	// Whether a living enemy stands next to _tile
	function hasAdjacentEnemy( _tile )
	{
		local actor = this.getContainer().getActor();
		foreach (tile in ::MSU.Tile.getNeighbors(_tile))
		{
			if (!tile.IsOccupiedByActor)
				continue;
			local other = tile.getEntity();
			if (other.isAlive() && !other.isDying() && !other.isNonCombatant() && !other.isAlliedWith(actor))
				return true;
		}
		return false;
	}

	// The tile to dash to: empty, next to both the starting tile and the target, at most 1 height level away from
	// either (same rule as vanilla Lunge). Returns null if there is none.
	function getDestinationTile( _originTile, _targetTile )
	{
		foreach (tile in ::MSU.Tile.getNeighbors(_targetTile))
		{
			if (tile.IsEmpty && tile.getDistanceTo(_originTile) == 1 && ::Math.abs(_originTile.Level - tile.Level) <= 1 && ::Math.abs(_targetTile.Level - tile.Level) <= 1)
				return tile;
		}
		return null;
	}

	function onVerifyTarget( _originTile, _targetTile )
	{
		return this.skill.onVerifyTarget(_originTile, _targetTile) && this.getDestinationTile(_originTile, _targetTile) != null;
	}

	function onUse( _user, _targetTile )
	{
		local startTile = _user.getTile();
		local destTile = this.getDestinationTile(startTile, _targetTile);
		if (destTile == null)
			return false;

		local tag = {
			User = _user,
			StartTile = startTile,
			TargetTile = _targetTile
		};
		this.getContainer().setBusy(true);
		_user.spawnTerrainDropdownEffect(startTile);
		::Tactical.getNavigator().teleport(_user, destTile, this.onDashDone.bindenv(this), tag, false, 3.0);
		return true;
	}

	// Landed next to the target: Ghostlike, possible Spearwall push-back, then the stab
	function onDashDone( _entity, _tag )
	{
		this.getContainer().setBusy(false);
		::NWM.Dagger.onDashLanded(_entity);

		if (this.isRepelled(_entity, _tag) || !_entity.isAlive() || _entity.isDying())
			return;

		local target = _tag.TargetTile.IsOccupiedByActor ? _tag.TargetTile.getEntity() : null;
		if (target == null || !target.isAlive() || target.isDying())
			return;

		// Strike (vanilla Lunge swaps the use sound for the attack sound in the same way)
		this.spawnAttackEffect(_tag.TargetTile, ::Const.Tactical.AttackEffectThrust);
		local dashSounds = this.m.SoundOnUse;
		this.m.SoundOnUse = this.m.SoundOnAttack;
		local isHit = this.attackEntity(_entity, target);
		this.m.SoundOnUse = dashSounds;

		// Dash back only after a hit, and only if this character is still standing and the starting tile is free
		if (!isHit || !_entity.isAlive() || _entity.isDying() || !_tag.StartTile.IsEmpty)
			return;

		this.getContainer().setBusy(true);
		::Time.scheduleEvent(::TimeUnit.Virtual, 150, this.onReturn.bindenv(this), _tag);	// let the hit play out first
	}

	function onReturn( _tag )
	{
		local user = _tag.User;
		if (!user.isAlive() || user.isDying() || !_tag.StartTile.IsEmpty)
		{
			this.getContainer().setBusy(false);
			return;
		}

		user.spawnTerrainDropdownEffect(user.getTile());
		::Tactical.getNavigator().teleport(user, _tag.StartTile, this.onReturnDone.bindenv(this), _tag, false, 3.0);
	}

	function onReturnDone( _entity, _tag )
	{
		this.getContainer().setBusy(false);
	}

	// Copy of vanilla Lunge's check: enemies next to the landing tile that attack anyone entering their reach
	// (Spearwall and similar) get to attack. If one hits and this character survives, it is pushed back a tile
	// towards where it came from, and the stab does not happen. As in vanilla, without a free tile to be pushed to
	// the stab still happens. Returns true if the stab must not happen.
	function isRepelled( _entity, _tag )
	{
		local myTile = _entity.getTile();
		local zoc = [];
		foreach (tile in ::MSU.Tile.getNeighbors(myTile))
		{
			if (!tile.IsOccupiedByActor)
				continue;
			local other = tile.getEntity();
			if (!other.isAlliedWith(_entity) && !other.getCurrentProperties().IsStunned)
				zoc.push(other);
		}

		foreach (other in zoc)
		{
			if (!other.onMovementInZoneOfControl(_entity, true) || !other.onAttackOfOpportunity(_entity, true))
				continue;

			if (_tag.StartTile.IsVisibleForPlayer || myTile.IsVisibleForPlayer)
				::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_entity) + " darts in and is repelled");

			if (!_entity.isAlive() || _entity.isDying())
				return true;

			local dir = myTile.getDirectionTo(_tag.StartTile);
			if (!myTile.hasNextTile(dir))
				continue;

			local tile = myTile.getNextTile(dir);
			if (tile.IsEmpty && ::Math.abs(tile.Level - myTile.Level) <= 1 && tile.getDistanceTo(other.getTile()) > 1)
			{
				::Time.scheduleEvent(::TimeUnit.Virtual, 50, function( _data ) {
					::Tactical.getNavigator().teleport(_data.User, _data.Tile, null, null, false);
				}, { User = _entity, Tile = tile });
				return true;
			}
		}
		return false;
	}
});
