// Full Force - hammer strike granted by Ironbreaker (nwm/hammer/hooks/skills/perks/perk_rf_deep_impact.nut).
//
// Added to every hammer while its wielder has Ironbreaker. Usable only with a charge: Ironbreaker grants one for
// every 120 armor damage dealt with hammers, they stack and last until the end of the battle. Each use spends one.
//
// Cost: 3 AP (FullForceAPCost) and 20 Fatigue (FullForceFatigueCost) on every hammer, then it spends all the AP left
// (on the character's own turn, idea from Hardened's Full Force). Damage: (weapon roll + bonus by weapon, ::NWM.Hammer.getFullForceFlatDamage) x (1 + FullForceDamagePerExtraAP per AP spent above the
// cost). The flat part is added to the damage roll like the weapon's own damage; the multiplier is a
// DamageTotalMult, so both also count against armor.
//
// On a hit: always Staggers. On a miss that the target's shield blocked: Staggers and knocks the target back one
// tile. "Blocked by the shield" uses the game's own rule (Modular Vanilla's MV_onAttackEntityMissed, which decides
// when the shield-block animation plays): a shield-relevant miss whose roll is within twice the shield's bonus of
// the chance to hit.
//
// Feel: Smite's swing, the Lindwurm's tail slam on a hit, and ::NWM.Hammer.playFullForceImpact (smash, dust burst,
// camera quake growing with the AP spent) on a hit and on a shield block.
// Uses Reforged's Deep Impact icons (that skill is no longer handed out: Ironbreaker replaced Deep Impact).
this.nwm_full_force_skill <- ::inherit("scripts/skills/skill", {
	m = {
		ExtraAP = null		// AP spent above the cost during the use in progress (null = not in use, see getExtraAP)
	},

	function create()
	{
		this.m.ID = "actives.nwm_full_force";
		this.m.Name = "Full Force";
		this.m.Description = "Put everything behind one blow. Nothing you have left is held back.";
		this.m.KilledString = "Crushed";
		this.m.Icon = "skills/rf_deep_impact_skill.png";
		this.m.IconDisabled = "skills/rf_deep_impact_skill_sw.png";
		this.m.Overlay = "rf_deep_impact_skill";
		this.m.SoundOnUse = [
			"sounds/combat/smash_01.wav",
			"sounds/combat/smash_02.wav",
			"sounds/combat/smash_03.wav"
		];
		this.m.SoundOnHit = [
			"sounds/enemies/lindwurm_tail_slam_hit_01.wav",
			"sounds/enemies/lindwurm_tail_slam_hit_03.wav"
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
		this.m.ActionPointCost = ::NWM.Hammer.FullForceAPCost;
		this.m.FatigueCost = ::NWM.Hammer.FullForceFatigueCost;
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

	// AP spent above the cost: the real number during a use, otherwise a preview of using it now (only on the
	// character's own turn, with the AP left after paying the cost). Shown in the tooltip and the damage preview.
	function getExtraAP()
	{
		if (this.m.ExtraAP != null)
			return this.m.ExtraAP;

		local container = this.getContainer();
		if (container == null || ::MSU.isNull(container.getActor()))
			return 0;

		local actor = container.getActor();
		if (!actor.isPlacedOnMap() || !::Tactical.TurnSequenceBar.isActiveEntity(actor))
			return 0;
		return ::Math.max(0, actor.getActionPoints() - this.getActionPointCost());
	}

	function getDamageMult( _extraAP )
	{
		return 1.0 + ::NWM.Hammer.FullForceDamagePerExtraAP * _extraAP;
	}

	// Bonus damage of the hammer this skill belongs to
	function getFlatDamage()
	{
		return ::NWM.Hammer.getFullForceFlatDamage(this.getItem());
	}

	function getTooltip()
	{
		local ret = this.getDefaultTooltip();
		local H = ::NWM.Hammer;
		local extra = this.getExtraAP();
		local pctPerAP = ::Math.round(H.FullForceDamagePerExtraAP * 100);

		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/regular_damage.png",
				text = "Deals " + ::MSU.Text.colorPositive("+" + this.getFlatDamage()) + " damage"
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/action_points.png",
				text = ::Reforged.Mod.Tooltips.parseString("Spends all remaining [Action Points|Concept.ActionPoints] during your [turn|Concept.Turn]: " + ::MSU.Text.colorPositive("+" + pctPerAP + "%") + " damage for each one" + (extra > 0 ? " (now " + ::MSU.Text.colorPositive(extra) + ", " + ::MSU.Text.colorPositive("+" + (pctPerAP * extra) + "%") + ")" : ""))
			},
			{
				id = 12,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("[Staggers|Skill+staggered_effect] the target on a hit")
			},
			{
				id = 13,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("If the target\'s shield stops the blow, it still [Staggers|Skill+staggered_effect] and knocks them back")
			}
		]);

		local charges = this.getCharges();
		local perk = this.getIronbreaker();
		local perCharge = H.FullForceArmorDamagePerCharge;
		local progress = perk == null ? 0 : perk.m.NWM_ChargeProgress;
		ret.push({
			id = 14,
			type = "text",
			icon = charges > 0 ? "ui/icons/special.png" : "ui/icons/warning.png",
			text = (charges > 0 ? "Charges: " + ::MSU.Text.colorPositive(charges) : ::MSU.Text.colorNegative("No charges.")) + " One for every " + ::MSU.Text.colorPositive(perCharge) + " armor damage dealt with hammers (next: " + progress + "/" + perCharge + ")"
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
	}

	// Modular Vanilla's AP preview: hovering a target with Full Force shows all AP spent
	function onCostsPreview( _costsPreview )
	{
		local preview = this.getContainer().getActor().getPreviewSkill();
		if (!::MSU.isNull(preview) && preview.getID() == this.getID())
			_costsPreview.actionPointsPreview = 0;	// AP left after the use
	}

	// Flat bonus on the damage roll, then the per-AP multiplier. Also used while building the tooltip and the
	// damage preview, so they show the damage of using it now.
	function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (_skill != this)
			return;

		local flat = this.getFlatDamage();
		_properties.DamageRegularMin += flat;
		_properties.DamageRegularMax += flat;
		_properties.DamageTotalMult *= this.getDamageMult(this.getExtraAP());
	}

	function onUse( _user, _targetTile )
	{
		local perk = this.getIronbreaker();
		if (perk != null)
			perk.NWM_spendCharge();

		// The AP cost is already paid (skill.use). On the user's own turn everything left goes into the blow.
		local extra = 0;
		if (::Tactical.TurnSequenceBar.isActiveEntity(_user))
		{
			extra = ::Math.max(0, _user.getActionPoints());
			_user.setActionPoints(0);
		}
		this.m.ExtraAP = extra;

		local target = _targetTile.getEntity();
		this.spawnAttackEffect(_targetTile, ::Const.Tactical.AttackEffectBash);

		// Melee hits are resolved right here (no projectile), so the effects land together with the hit.
		// A shield block is handled in MV_onAttackEntityMissed, during the attack.
		local hit = this.attackEntity(_user, target);
		this.m.ExtraAP = null;

		if (!_user.isAlive() || _user.isDying())
			return hit;

		if (hit)
		{
			::NWM.Hammer.playFullForceImpact(_targetTile, extra, this.getActionPointCost());
			this.applyStagger(_user, target, _targetTile);
		}
		return hit;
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

		::NWM.Hammer.playFullForceImpact(targetTile, this.m.ExtraAP == null ? 0 : this.m.ExtraAP, this.getActionPointCost());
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
