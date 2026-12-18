// T6 Ironbreaker - replaces Reforged's Deep Impact (same perk ID "perk.rf_deep_impact" and icon, so existing
// characters keep the perk; renamed in nwm/hammer/hooks/config/strings.nut).
//
// Counts the armor damage the character deals with hammer attacks during the battle. Every 120 of it
// (::NWM.Hammer.FollowThroughArmorDamagePerCharge) grants a charge of Follow Through
// (scripts/skills/actives/nwm_follow_through_skill.nut), the hammer strike this perk adds to every hammer.
// Charges stack and last until the end of the battle; using Follow Through spends one. All hammer hits count, also
// attacks of opportunity and Rebuke counterattacks, except Follow Through's own hits.
// The leftover below 120 carries over to the next hit (NWM_ChargeProgress), so a single big hit can grant
// several charges at once.
//
// While the character has charges, the perk shows up in the status effect row (icon + mini icon above the
// character) with the number of charges.
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_deep_impact", function(q) {
	q.m.NWM_ArmorDamageDealt <- 0;	// armor damage dealt this battle (kept for reference; not used by any number now)
	q.m.NWM_Charges <- 0;			// Follow Through charges
	q.m.NWM_ChargeProgress <- 0;	// armor damage counted towards the next charge (0 to FollowThroughArmorDamagePerCharge - 1)
	q.m.NWM_IsRefreshNeeded <- false;	// a charge was gained during the attack in progress (see onAnySkillExecuted)

	q.create = @(__original) { function create()
	{
		__original();
		this.m.Name = ::Const.Strings.PerkName.RF_DeepImpact;	// "Ironbreaker", set in strings.nut
		this.m.Type = this.m.Type | ::Const.SkillType.StatusEffect;
		this.m.IconMini = "nwm_ironbreaker_mini";	// brushes/nwm_icons.brush
	}}.create;

	// Visible only while there are charges
	q.isHidden = @(__original) { function isHidden()
	{
		return this.m.NWM_Charges <= 0 || __original();
	}}.isHidden;

	q.getName = @(__original) { function getName()
	{
		local name = __original();
		return this.m.NWM_Charges > 0 ? name + " (x" + this.m.NWM_Charges + ")" : name;
	}}.getName;

	q.getTooltip = @(__original) { function getTooltip()
	{
		local ret = __original();
		if (this.m.NWM_Charges > 0)
		{
			ret.push({
				id = 20,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive(this.m.NWM_Charges) + " [$ $|Skill+nwm_follow_through_skill] " + (this.m.NWM_Charges == 1 ? "charge" : "charges"))
			});
		}
		return ret;
	}}.getTooltip;

	// ---- Follow Through on every hammer. Replaces Reforged's Deep Impact, which added the Deep Impact attack here.
	q.onEquip = @() { function onEquip( _item )
	{
		if (!::NWM.Hammer.isHammer(_item))
			return;

		_item.addSkill(::Reforged.new("scripts/skills/actives/nwm_follow_through_skill", function(o) {
			o.m.DirectDamageMult = _item.m.DirectDamageMult;
			o.m.ActionPointCost = ::NWM.Hammer.getFollowThroughAPCost(_item);	// set before it is added, so it is the base cost
		}));
	}}.onEquip;

	q.onAdded = @() { function onAdded()
	{
		local weapon = this.getContainer().getActor().getMainhandItem();
		if (weapon != null)
			this.onEquip(weapon);
	}}.onAdded;

	// Removes Follow Through again when the perk is removed (e.g. perk refund), like Reforged did for its Deep Impact attack
	q.onRemoved = @() { function onRemoved()
	{
		local weapon = this.getContainer().getActor().getMainhandItem();
		if (weapon == null || !::NWM.Hammer.isHammer(weapon))
			return;

		foreach (s in weapon.getSkills())
		{
			if (s.getID() == "actives.nwm_follow_through")
			{
				weapon.removeSkill(s);
				break;
			}
		}
	}}.onRemoved;

	// ---- Counting armor damage, at any time (also attacks of opportunity and Rebuke)
	q.onTargetHit = @(__original) { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		__original(_skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor);
		if (!::NWM.Hammer.isHammerAttack(_skill) || _damageInflictedArmor <= 0)
			return;		// only armor damage from hammer attacks counts
		if (_skill.getID() == "actives.nwm_follow_through")
			return;		// Follow Through's own hits don't build charges

		local armorDamage = ::Math.round(_damageInflictedArmor);
		this.m.NWM_ArmorDamageDealt += armorDamage;
		this.m.NWM_ChargeProgress += armorDamage;

		local gained = 0;
		while (this.m.NWM_ChargeProgress >= ::NWM.Hammer.FollowThroughArmorDamagePerCharge)
		{
			this.m.NWM_ChargeProgress -= ::NWM.Hammer.FollowThroughArmorDamagePerCharge;
			gained++;
		}
		if (gained == 0)
			return;

		this.m.NWM_Charges += gained;
		this.m.NWM_IsRefreshNeeded = true;

		// Ring the bell where the blow landed (on the attacker if the blow killed the target), flash the
		// Ironbreaker icon over the character (brushes/nwm_icons.brush) and log it
		local actor = this.getContainer().getActor();
		local isTargetAlive = _targetEntity.isAlive() && !_targetEntity.isDying() && _targetEntity.isPlacedOnMap();
		::NWM.Hammer.playChargeSound(isTargetAlive ? _targetEntity : actor);
		if (actor.isPlacedOnMap())
			this.spawnIcon("nwm_ironbreaker", actor.getTile());
		if (!actor.isHiddenToPlayer())
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " breaks through: Follow Through " + ::MSU.Text.colorPositive("x" + this.m.NWM_Charges));
	}}.onTargetHit;

	// Refreshes the skill bar and the status effect row once the attack that gained a charge is over
	q.onAnySkillExecuted = @(__original) { function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		__original(_skill, _targetTile, _targetEntity, _forFree);
		if (!this.m.NWM_IsRefreshNeeded)
			return;

		this.m.NWM_IsRefreshNeeded = false;
		local actor = this.getContainer().getActor();
		if (actor.isAlive())
			actor.getSkills().update();
	}}.onAnySkillExecuted;

	// ---- Used by Follow Through

	q.NWM_spendCharge <- function()
	{
		this.m.NWM_Charges = ::Math.max(0, this.m.NWM_Charges - 1);
		this.m.NWM_IsRefreshNeeded = true;
	}

	// ---- Reset: everything belongs to one battle

	q.NWM_reset <- function()
	{
		this.m.NWM_ArmorDamageDealt = 0;
		this.m.NWM_Charges = 0;
		this.m.NWM_ChargeProgress = 0;
		this.m.NWM_IsRefreshNeeded = false;
	}

	q.onCombatStarted = @(__original) { function onCombatStarted()
	{
		__original();
		this.NWM_reset();
	}}.onCombatStarted;

	q.onCombatFinished = @(__original) { function onCombatFinished()
	{
		__original();
		this.NWM_reset();
	}}.onCombatFinished;
});
