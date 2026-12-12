// Follow Through - hammer strike granted by Ironbreaker (nwm/hammer/hooks/skills/perks/perk_rf_deep_impact.nut).
//
// Added to every hammer while its wielder has Ironbreaker. Usable only with a charge: Ironbreaker grants one for
// every 120 armor damage dealt with hammers, they stack and last until the end of the battle. Each use spends one.
//
// Hits exactly like the hammer's main attack (::NWM.Hammer.FollowThroughPrimaryAttacks: Hammer, Smite, Batter, Sunder):
// same damage and modifiers (that skill's onAnySkillUsed is run for this one), armor ignore, damage type, injuries,
// sounds, and Smite's Stagger on a hit. Only the cost differs: 1 AP with one-handed hammers and 3 AP with two-handed
// ones (FollowThroughAPCostOneHanded / TwoHanded, set by Ironbreaker when it adds the skill), 5 Fatigue (less with
// Hammer Mastery). Its hits count as hammer hits for Steadfast and Rattled, but not for Ironbreaker charges.
// On a miss that the target's shield blocked (as Full Force did): Staggers and knocks the target back one tile.
// "Blocked by the shield" uses the game's own rule (Modular Vanilla's MV_onAttackEntityMissed, which decides when the
// shield-block animation plays): a shield-relevant miss whose roll is within twice the shield's bonus of the chance to hit.
// Uses Reforged's Deep Impact icons (that skill is no longer handed out: Ironbreaker replaced Deep Impact).
this.nwm_follow_through_skill <- ::inherit("scripts/skills/skill", {
	m = {
		NWM_CopiedFrom = null		// ID of the main attack whose looks and damage type were last copied
	},

	function create()
	{
		this.m.ID = "actives.nwm_follow_through";
		this.m.Name = "Follow Through";
		this.m.Description = "The plate is already cracked. Strike again before they can steady themselves.";
		this.m.KilledString = "Crushed";
		this.m.Icon = "skills/rf_deep_impact_skill.png";
		this.m.IconDisabled = "skills/rf_deep_impact_skill_sw.png";
		this.m.Overlay = "rf_deep_impact_skill";
		this.m.SoundOnUse = [
			"sounds/combat/hammer_strike_01.wav",
			"sounds/combat/hammer_strike_02.wav",
			"sounds/combat/hammer_strike_03.wav"
		];
		this.m.SoundOnHit = [
			"sounds/combat/hammer_strike_hit_01.wav",
			"sounds/combat/hammer_strike_hit_02.wav",
			"sounds/combat/hammer_strike_hit_03.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.OffensiveTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = true;
		this.m.IsStacking = false;
		this.m.IsAttack = true;
		this.m.IsWeaponSkill = true;
		this.m.IsIgnoredAsAOO = true;		// never used for attacks of opportunity or Rebuke
		this.m.InjuriesOnBody = ::Const.Injury.BluntBody;	// also makes it a Blunt attack (MSU damage type)
		this.m.InjuriesOnHead = ::Const.Injury.BluntHead;
		this.m.DirectDamageMult = 0.5;		// replaced by the hammer's own value when Ironbreaker adds the skill
		this.m.ActionPointCost = ::NWM.Hammer.FollowThroughAPCostOneHanded;	// replaced by the hammer's cost, see above
		this.m.FatigueCost = ::NWM.Hammer.FollowThroughFatigueCost;
		this.m.MinRange = 1;
		this.m.MaxRange = 1;				// the hammer's reach, see onItemSet
		this.m.ChanceDecapitate = 0;
		this.m.ChanceDisembowel = 0;
		this.m.ChanceSmash = 50;
		this.m.AIBehaviorID = ::Const.AI.Behavior.ID.AttackDefault;
	}

	// Ironbreaker on the same character, or null (e.g. on the dummy player that builds perk tooltips)
	function getIronbreaker()
	{
		local container = this.getContainer();
		return container == null ? null : container.getSkillByID("perk.rf_deep_impact");
	}

	function getCharges()
	{
		local perk = this.getIronbreaker();
		return perk == null ? 0 : perk.m.NWM_Charges;
	}

	// The hammer's main attack, whose hit Follow Through copies, or null
	function getPrimaryAttack()
	{
		local item = this.getItem();
		if (::MSU.isNull(item))
			return null;

		foreach (id in ::NWM.Hammer.FollowThroughPrimaryAttacks)
		{
			foreach (s in item.getSkills())
			{
				if (s.getID() == id)
					return s;
			}
		}
		return null;
	}

	// Takes over the main attack's armor ignore, damage type, injuries, kill text and sounds (once per main attack)
	function copyPrimaryAttack( _primary )
	{
		if (this.m.NWM_CopiedFrom == _primary.getID())
			return;

		this.m.NWM_CopiedFrom = _primary.getID();
		this.m.DirectDamageMult = _primary.m.DirectDamageMult;
		this.m.DamageType = clone _primary.m.DamageType;
		this.m.InjuriesOnBody = _primary.m.InjuriesOnBody;
		this.m.InjuriesOnHead = _primary.m.InjuriesOnHead;
		this.m.ChanceDecapitate = _primary.m.ChanceDecapitate;
		this.m.ChanceDisembowel = _primary.m.ChanceDisembowel;
		this.m.ChanceSmash = _primary.m.ChanceSmash;
		this.m.KilledString = _primary.m.KilledString;
		this.m.SoundOnUse = _primary.m.SoundOnUse;
		this.m.SoundOnHit = _primary.m.SoundOnHit;
	}

	function getTooltip()
	{
		local ret = this.getDefaultTooltip();
		local primary = this.getPrimaryAttack();
		if (primary != null)
		{
			ret.push({
				id = 9,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Strikes exactly like " + primary.getName() + (primary.getID() == "actives.smite" ? ", and Staggers on a hit" : "")
			});
		}
		local perCharge = ::NWM.Hammer.FollowThroughArmorDamagePerCharge;
		local charges = this.getCharges();
		local perk = this.getIronbreaker();
		local progress = perk == null ? 0 : perk.m.NWM_ChargeProgress;
		ret.push({
			id = 10,
			type = "text",
			icon = charges > 0 ? "ui/icons/special.png" : "ui/icons/warning.png",
			text = (charges > 0 ? "Charges: " + ::MSU.Text.colorPositive(charges) : ::MSU.Text.colorNegative("No charges.")) + " One for every " + ::MSU.Text.colorPositive(perCharge) + " armor damage dealt with hammers (next: " + progress + "/" + perCharge + ")"
		});
		ret.push({
			id = 11,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString("If the target\'s shield stops the blow, it still [Staggers|Skill+staggered_effect] and knocks them back")
		});
		return ret;
	}

	// Reach of the hammer it is attached to: 2 tiles for the Polehammer and Halberd
	function onItemSet()
	{
		this.skill.onItemSet();
		this.m.MaxRange = this.getItem().getRangeMax();
	}

	function isUsable()
	{
		return this.getCharges() > 0 && this.skill.isUsable();
	}

	// Hammer Mastery's Fatigue discount. Multiplied, not set, like Modular Vanilla does for the vanilla hammer skills
	// (MSU resets FatigueCostMult before every update, so other changes stack with this one).
	function onAfterUpdate( _properties )
	{
		if (_properties.IsSpecializedInHammers)
			this.m.FatigueCostMult *= ::Const.Combat.WeaponSpecFatigueMult;

		local primary = this.getPrimaryAttack();
		if (primary != null)
			this.copyPrimaryAttack(primary);
	}

	// The main attack's own damage and hit modifiers (Smite +20 damage, Hammer and Batter at least 10 through armor,
	// Batter's adjacency penalty, Sunder's bonuses...), applied as if that attack were used
	function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		this.skill.onAnySkillUsed(_skill, _targetEntity, _properties);
		if (_skill != this)
			return;

		local primary = this.getPrimaryAttack();
		if (primary == null)
			return;

		primary.onAnySkillUsed(primary, _targetEntity, _properties);
		this.m.HitChanceBonus = primary.m.HitChanceBonus;
	}

	function onUse( _user, _targetTile )
	{
		local perk = this.getIronbreaker();
		if (perk != null)
			perk.NWM_spendCharge();

		local primary = this.getPrimaryAttack();
		local isSmite = primary != null && primary.getID() == "actives.smite";
		local isSunder = primary != null && primary.getID() == "actives.strike";
		this.spawnAttackEffect(_targetTile, isSunder ? ::Const.Tactical.AttackEffectSplitShield : ::Const.Tactical.AttackEffectBash);
		local success = this.attackEntity(_user, _targetTile.getEntity());
		if (!_user.isAlive() || _user.isDying())
			return success;

		// Smite's Stagger on a hit
		if (isSmite && success && _targetTile.IsOccupiedByActor && !_targetTile.getEntity().isNonCombatant())
			this.applyStagger(_user, _targetTile.getEntity(), _targetTile);

		return success;
	}

	// The target's shield stopped the blow (same rule as the game's shield-block animation): Stagger and knock back
	function MV_onAttackEntityMissed( _attackInfo )
	{
		this.skill.MV_onAttackEntityMissed(_attackInfo);

		local target = _attackInfo.Target;
		local user = _attackInfo.User;
		if (!this.m.IsShieldRelevant || target == null || !target.isAlive() || !target.isPlacedOnMap())
			return;

		local shield = target.getItems().getItemAtSlot(::Const.ItemSlot.Offhand);
		if (shield == null || !shield.isItemType(::Const.Items.ItemType.Shield))
			return;
		if (_attackInfo.Roll > _attackInfo.ChanceToHit + this.MV_getShieldBonus(target) * 2)
			return;

		local targetTile = target.getTile();
		if (!user.isHiddenToPlayer() && targetTile.IsVisibleForPlayer)
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(target) + "\'s shield takes the full force of the blow");

		this.applyStagger(user, target, targetTile);
		this.knockBack(user, target, targetTile);
	}

	// Same as Smite's Stagger
	function applyStagger( _user, _target, _targetTile )
	{
		if (!_target.isAlive() || _target.isNonCombatant())
			return;

		local stagger = ::new("scripts/skills/effects/staggered_effect");
		_target.getSkills().add(stagger);
		if (!_user.isHiddenToPlayer() && _targetTile.IsVisibleForPlayer)
			::Tactical.EventLog.log(stagger.getLogEntryOnAdded(::Const.UI.getColorizedEntityName(_user), ::Const.UI.getColorizedEntityName(_target)));
	}

	// Vanilla Knock Back's push: one tile away from the user (or to either side of that), not onto a tile more than
	// one level higher. Ends Shieldwall, Spearwall and Riposte. Not on rooted or knockback-immune targets.
	function knockBack( _user, _target, _targetTile )
	{
		local p = _target.getCurrentProperties();
		if (!_target.isAlive() || p.IsImmuneToKnockBackAndGrab || p.IsRooted)
			return;

		local knockToTile = this.findTileToKnockBackTo(_user.getTile(), _targetTile);
		if (knockToTile == null)
			return;

		if (!_user.isHiddenToPlayer() && (_targetTile.IsVisibleForPlayer || knockToTile.IsVisibleForPlayer))
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " has knocked back " + ::Const.UI.getColorizedEntityName(_target));

		local skills = _target.getSkills();
		skills.removeByID("effects.shieldwall");
		skills.removeByID("effects.spearwall");
		skills.removeByID("effects.riposte");

		::Tactical.State.handleInvoluntaryMovement(_target, _user, _targetTile, knockToTile, this, null, null);
	}

	// Copy of vanilla knock_back.findTileToKnockBackTo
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
