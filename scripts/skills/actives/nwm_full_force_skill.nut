// Full Force - hammer strike granted by Ironbreaker (nwm/hammer/hooks/skills/perks/perk_rf_deep_impact.nut).
//
// Added to every hammer while its wielder has Ironbreaker. Usable only with a charge: Ironbreaker grants one for
// every 120 armor damage dealt with hammers, they stack and last until the end of the battle. Each use spends one.
// Damage: the weapon's regular damage plus a flat bonus of FullForceArmorDamagePct (25%) of all the armor damage the
// character has dealt with hammers this battle (counted by Ironbreaker). The bonus is added to the damage roll, like the weapon's
// own damage, so it is affected by the same multipliers (armor damage, Hammer Mastery, Killing Frenzy...).
// The skill's own hits count towards that total and towards the next charge.
// Uses Reforged's Deep Impact icons (that skill is no longer handed out: Ironbreaker replaced Deep Impact).
this.nwm_full_force_skill <- ::inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "actives.nwm_full_force";
		this.m.Name = "Full Force";
		this.m.Description = "Everything the armor of your foes has cost you, paid back in a single blow.";
		this.m.KilledString = "Crushed";
		this.m.Icon = "skills/rf_deep_impact_skill.png";
		this.m.IconDisabled = "skills/rf_deep_impact_skill_sw.png";
		this.m.Overlay = "rf_deep_impact_skill";
		// Heavy sounds: Smite's big swing, and the Lindwurm's tail slam for the hit. On a hit a smash is layered on top
		// of it together with the dust and the camera quake (::NWM.Hammer.playFullForceImpact, see onUse).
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
		this.m.ActionPointCost = 3;
		this.m.FatigueCost = 25;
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

	function getBonusDamage()
	{
		local perk = this.getIronbreaker();
		return perk == null ? 0 : perk.NWM_getFullForceBonus();
	}

	function getTooltip()
	{
		local ret = this.getDefaultTooltip();
		local perk = this.getIronbreaker();
		local armorDamage = perk == null ? 0 : perk.m.NWM_ArmorDamageDealt;

		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/regular_damage.png",
			text = "Deals " + ::MSU.Text.colorPositive("+" + this.getBonusDamage()) + " damage: " + ::MSU.Text.colorPositive(::Math.round(::NWM.Hammer.FullForceArmorDamagePct * 100) + "%") + " of the " + ::MSU.Text.colorDamage(armorDamage) + " armor damage dealt with hammers this battle"
		});

		local charges = this.getCharges();
		local perCharge = ::NWM.Hammer.FullForceArmorDamagePerCharge;
		local progress = perk == null ? 0 : perk.m.NWM_ChargeProgress;
		ret.push({
			id = 11,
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

	// The bonus is added to the damage roll. Also used while building the tooltip, so the damage shown includes it.
	function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (_skill != this)
			return;

		local bonus = this.getBonusDamage();
		_properties.DamageRegularMin += bonus;
		_properties.DamageRegularMax += bonus;
	}

	function onUse( _user, _targetTile )
	{
		local perk = this.getIronbreaker();
		if (perk != null)
			perk.NWM_spendCharge();

		// The bonus is read before the attack: the hit itself adds armor damage to the total
		local bonus = this.getBonusDamage();
		this.spawnAttackEffect(_targetTile, ::Const.Tactical.AttackEffectBash);

		// Melee hits are resolved right here (no projectile), so the impact lands together with the hit
		local hit = this.attackEntity(_user, _targetTile.getEntity());
		if (hit)
			::NWM.Hammer.playFullForceImpact(_targetTile, bonus);
		return hit;
	}
});
