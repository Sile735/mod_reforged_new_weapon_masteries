// Heavy Throw - from the Heavy Hand perk (see nwm/throwing/throwing_helpers.nut).
// A javelin or axe throw put behind the whole body: the weapon's own throw (accuracy, range, projectile, sounds,
// ammo, armor penetration) for more AP and Fatigue, with extra armor penetration and a knockback on hit.
// Everything weapon-specific is copied from the weapon's own throw skill in onAfterUpdate, and its hit chance
// modifiers are applied by calling that skill's onAnySkillUsed, so Reforged's changes to the throws carry over.
// ("base" is a reserved word in Squirrel, hence m.Base / baseSkill.)
this.nwm_heavy_throw_skill <- ::inherit("scripts/skills/skill", {
	m = {
		Base = null	// weak reference to the weapon's own throw skill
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
		return ::MSU.isNull(this.m.Base) ? null : this.m.Base;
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

		local ammo = this.getAmmo();
		ret.push(ammo > 0 ? {
			id = 22,
			type = "text",
			icon = "ui/icons/ammo.png",
			text = "Has " + ::MSU.Text.colorPositive(ammo) + " throws left"
		} : {
			id = 22,
			type = "text",
			icon = "ui/tooltips/warning.png",
			text = ::MSU.Text.colorNegative("Nothing left to throw")
		});

		if (::Tactical.isActive() && this.getContainer().getActor().isEngagedInMelee())
		{
			ret.push({
				id = 23,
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

	function getAmmo()
	{
		local item = this.getContainer().getActor().getMainhandItem();
		return item == null ? 0 : item.getAmmo();
	}

	function consumeAmmo()
	{
		local item = this.getContainer().getActor().getMainhandItem();
		if (item != null)
			item.consumeAmmo();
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
	}

	// ---- Knockback on hit (vanilla Knock Back: same tile search, immunities and fall damage)

	function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		if (_skill != this || !_targetEntity.isAlive() || _targetEntity.isDying())
			return;

		local user = this.getContainer().getActor();
		local props = _targetEntity.getCurrentProperties();
		if (props.IsImmuneToKnockBackAndGrab || props.IsRooted)
			return;

		if (::Math.rand(1, 100) > ::NWM.Throwing.getKnockbackChance(user, _targetEntity))
			return;

		local targetTile = _targetEntity.getTile();
		local knockToTile = this.findTileToKnockBackTo(user.getTile(), targetTile);
		if (knockToTile == null)
			return;

		if (!user.isHiddenToPlayer() && (targetTile.IsVisibleForPlayer || knockToTile.IsVisibleForPlayer))
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(user) + "\'s heavy throw knocks " + ::Const.UI.getColorizedEntityName(_targetEntity) + " back");

		local skills = _targetEntity.getSkills();
		skills.removeByID("effects.shieldwall");
		skills.removeByID("effects.spearwall");
		skills.removeByID("effects.riposte");

		_targetEntity.setCurrentMovementType(::Const.Tactical.MovementType.Involuntary);
		local damage = ::Math.max(0, ::Math.abs(knockToTile.Level - targetTile.Level) - 1) * ::Const.Combat.FallingDamage;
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

	// Straight away from the thrower, else one of the two neighbouring directions (vanilla Knock Back)
	function findTileToKnockBackTo( _userTile, _targetTile )
	{
		local dir = _userTile.getDirectionTo(_targetTile);
		foreach (d in [dir, dir - 1 >= 0 ? dir - 1 : 5, dir + 1 <= 5 ? dir + 1 : 0])
		{
			if (!_targetTile.hasNextTile(d))
				continue;
			local tile = _targetTile.getNextTile(d);
			if (tile.IsEmpty && tile.Level - _targetTile.Level <= 1)
				return tile;
		}
		return null;
	}
});
