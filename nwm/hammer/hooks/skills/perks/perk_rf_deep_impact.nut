// T6 Ironbreaker - replaces Reforged's Deep Impact (same perk ID "perk.rf_deep_impact" and icon, so existing
// characters keep the perk; renamed in nwm/hammer/hooks/config/strings.nut).
//
// When your hammer hit fully breaks a heavy armor piece (::NWM.Hammer.isArmorBreak), your next Batter, Smite,
// Destroy Armor, Demolish Armor, Shatter, Pummel or Split Shield costs 3 AP less, deals 50% damage
// and builds 50% Fatigue (::NWM.Hammer.IronbreakerSkills). Once per turn.
// Two-handed hammers gain Pummel, and Shatter gets +5% chance to hit (hooks/skills/actives/hammer_skills.nut).
//
// Break damage: every full armor break (not only once per turn) drives the blow through. The wearer takes
// IronbreakerBreakDamagePct of the armor damage that hit dealt, as damage ignoring armor on the same body part,
// times the attacker's head multiplier on a head break. A discounted follow-up deals half the armor damage, so
// its break damage is halved with it. Additional Fur Padding on the broken body armor stops it
// (::NWM.Hammer.hasBreakPadding). It lands together with the break sound (ArmorBreakSoundDelay), after the hit is
// fully resolved: if it killed the target at once, other on-hit effects of the same hit (Rattle's break stacks)
// would find the target dead and its armor dropped.
//
// Breaks count at any time, also from attacks of opportunity and Rebuke counterattacks during the enemies' turns
// (free uses of the attack skill, which MSU also reports through onAnySkillExecuted). A discount gained that way
// waits for your next turn. Free attacks never use the discount up and are never halved.
//
// States:
//   NWM_IsBreakPending   - the attack in progress broke armor; becomes a ready discount once the attack is over
//   NWM_IsDiscountReady  - the next eligible skill is discounted (AP in onAfterUpdate, damage in onAnySkillUsed,
//                          Fatigue through FatigueCostMult). Used up by that skill, lost at the end of your turn.
//   NWM_IsUsedThisTurn   - the discount was already granted since your last turn started (reset at turn start)
// While the discount is ready, the perk shows up in the status effect row (icon + mini icon above the character),
// like the Mace Mastery's Melee Defense bonus.
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_deep_impact", function(q) {
	q.m.NWM_IsBreakPending <- false;
	q.m.NWM_IsDiscountReady <- false;
	q.m.NWM_IsUsedThisTurn <- false;

	q.create = @(__original) { function create()
	{
		__original();
		this.m.Name = ::Const.Strings.PerkName.RF_DeepImpact;	// "Ironbreaker", set in strings.nut
		this.m.Type = this.m.Type | ::Const.SkillType.StatusEffect;
		this.m.IconMini = "nwm_ironbreaker_mini";	// brushes/nwm_icons.brush
	}}.create;

	// Visible only while the discount is ready
	q.isHidden = @(__original) { function isHidden()
	{
		return !this.m.NWM_IsDiscountReady || __original();
	}}.isHidden;

	q.getTooltip = @(__original) { function getTooltip()
	{
		local ret = __original();
		if (this.m.NWM_IsDiscountReady)
		{
			ret.push({
				id = 20,
				type = "text",
				icon = "ui/icons/action_points.png",
				text = ::Reforged.Mod.Tooltips.parseString("The next [$ $|Skill+hammer], [$ $|Skill+smite_skill], [$ $|Skill+crush_armor], [$ $|Skill+demolish_armor_skill], [$ $|Skill+shatter_skill], [$ $|Skill+rf_pummel_skill] or [$ $|Skill+split_shield] costs " + ::MSU.Text.colorPositive(::NWM.Hammer.IronbreakerAPDiscount) + " [Action Points|Concept.ActionPoints] less, deals " + ::MSU.Text.colorNegative(::Math.round(::NWM.Hammer.IronbreakerDamageMult * 100) + "%") + " damage and builds " + ::MSU.Text.colorPositive(::Math.round(::NWM.Hammer.IronbreakerFatigueMult * 100) + "%") + " [Fatigue|Concept.Fatigue]. Lost at the end of your [turn|Concept.Turn]")
			});
		}
		return ret;
	}}.getTooltip;

	// ---- Pummel for two-handed hammers (moved here from Reforged's Hammer Mastery, same code).
	// Replaces Reforged's Deep Impact, which added the Deep Impact attack to hammers here.
	q.onEquip = @() { function onEquip( _item )
	{
		if (_item.isItemType(::Const.Items.ItemType.TwoHanded) && ::NWM.Hammer.isHammer(_item))
		{
			_item.addSkill(::Reforged.new("scripts/skills/actives/rf_pummel_skill", function(o) {
				o.m.DirectDamageMult = _item.m.DirectDamageMult;
			}));
		}
	}}.onEquip;

	q.onAdded = @() { function onAdded()
	{
		local weapon = this.getContainer().getActor().getMainhandItem();
		if (weapon != null)
			this.onEquip(weapon);
	}}.onAdded;

	// Removes Pummel again when the perk is removed (e.g. perk refund), like Reforged did for its Deep Impact attack
	q.onRemoved = @() { function onRemoved()
	{
		local weapon = this.getContainer().getActor().getMainhandItem();
		if (weapon == null || !::NWM.Hammer.isHammer(weapon))
			return;

		foreach (s in weapon.getSkills())
		{
			if (s.getID() == "actives.rf_pummel")
			{
				weapon.removeSkill(s);
				break;
			}
		}
	}}.onRemoved;

	// ---- Break detection, at any time (also attacks of opportunity and Rebuke). The break sound plays for every
	// break, also after the discount was already granted.
	q.onTargetHit = @(__original) { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		__original(_skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor);
		if (!::NWM.Hammer.isHammerAttack(_skill) || !::NWM.Hammer.isArmorBreak(_targetEntity, _bodyPart, _damageInflictedArmor))
			return;

		::NWM.Hammer.playArmorBreakSound(_targetEntity);
		this.NWM_scheduleBreakDamage(_targetEntity, _bodyPart, _damageInflictedArmor);

		if (!this.m.NWM_IsUsedThisTurn && !this.m.NWM_IsDiscountReady)
			this.m.NWM_IsBreakPending = true;
	}}.onTargetHit;

	// The blow driving through the broken armor (see the header). Values are taken now, at the moment of the hit.
	q.NWM_scheduleBreakDamage <- function( _target, _bodyPart, _armorDamage )
	{
		if (!_target.isAlive() || ::NWM.Hammer.hasBreakPadding(_target, _bodyPart))
			return;

		local damage = ::Math.round(_armorDamage * ::NWM.Hammer.IronbreakerBreakDamagePct);
		if (damage <= 0)
			return;

		local actor = this.getContainer().getActor();
		::Time.scheduleEvent(::TimeUnit.Virtual, ::NWM.Hammer.ArmorBreakSoundDelay, ::NWM.Hammer.dealBreakDamage.bindenv(::NWM.Hammer), {
			Attacker = actor,
			Target = _target,
			Perk = this,
			BodyPart = _bodyPart,
			BodyDamageMult = actor.getCurrentProperties().DamageAgainstMult[_bodyPart],
			Damage = damage
		});
	}

	// After a skill use: first use up a ready discount (if this skill was discounted), then turn a break of this
	// attack into a ready discount. In this order the breaking attack never uses up its own discount.
	// Free uses (attacks of opportunity, Rebuke) cost no AP, so they never use up the discount.
	q.onAnySkillExecuted = @(__original) { function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		__original(_skill, _targetTile, _targetEntity, _forFree);
		local actor = this.getContainer().getActor();
		local changed = false;

		if (this.m.NWM_IsDiscountReady && !_forFree && ::NWM.Hammer.isIronbreakerSkill(_skill))
		{
			this.m.NWM_IsDiscountReady = false;
			changed = true;
		}

		if (this.m.NWM_IsBreakPending)
		{
			this.m.NWM_IsBreakPending = false;
			if (actor.isAlive())
			{
				this.m.NWM_IsDiscountReady = true;
				this.m.NWM_IsUsedThisTurn = true;
				changed = true;

				// Flash the Ironbreaker icon over the character (brushes/nwm_icons.brush) and log it
				if (actor.isPlacedOnMap())
					this.spawnIcon("nwm_ironbreaker", actor.getTile());
				if (!actor.isHiddenToPlayer())
					::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " breaks through: the next hammer skill costs " + ::MSU.Text.colorPositive(::NWM.Hammer.IronbreakerAPDiscount) + " AP less");
			}
		}

		if (changed)
			actor.getSkills().update();	// refresh the AP costs shown on the skill bar
	}}.onAnySkillExecuted;

	// ---- The discount itself

	// AP and Fatigue: same approach as Reforged's Polearm Mastery - adjust the weapon skills after the skill
	// container's update reset them (Modular Vanilla makes the hammer skills' own changes incremental).
	q.onAfterUpdate = @(__original) { function onAfterUpdate( _properties )
	{
		__original(_properties);
		if (!this.m.NWM_IsDiscountReady)
			return;

		local weapon = this.getContainer().getActor().getMainhandItem();
		if (weapon == null || !::NWM.Hammer.isHammer(weapon))
			return;

		foreach (skill in weapon.getSkills())
		{
			if (!::NWM.Hammer.isIronbreakerSkill(skill))
				continue;
			skill.m.ActionPointCost = ::Math.max(1, skill.m.ActionPointCost - ::NWM.Hammer.IronbreakerAPDiscount);
			skill.m.FatigueCostMult *= ::NWM.Hammer.IronbreakerFatigueMult;
		}
	}}.onAfterUpdate;

	// Damage: also lowers the damage shown in the skill's tooltip while the discount is ready.
	// Split Shield's shield damage does not use these properties; it is halved in hammer_skills.nut.
	// Only on this character's own turn: free attacks during the enemies' turns keep their full damage.
	q.onAnySkillUsed = @(__original) { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		__original(_skill, _targetEntity, _properties);
		if (this.m.NWM_IsDiscountReady && ::NWM.Hammer.isIronbreakerSkill(_skill) && ::Tactical.TurnSequenceBar.isActiveEntity(this.getContainer().getActor()))
			_properties.DamageTotalMult *= ::NWM.Hammer.IronbreakerDamageMult;
	}}.onAnySkillUsed;

	// ---- Reset

	q.NWM_reset <- function()
	{
		this.m.NWM_IsBreakPending = false;
		this.m.NWM_IsDiscountReady = false;
		this.m.NWM_IsUsedThisTurn = false;
	}

	// A discount gained during the enemies' turns is kept for this turn and counts as this turn's discount
	// (once per turn); otherwise the once-per-turn lock is released.
	q.onTurnStart = @(__original) { function onTurnStart()
	{
		__original();
		this.m.NWM_IsBreakPending = false;
		this.m.NWM_IsUsedThisTurn = this.m.NWM_IsDiscountReady;
	}}.onTurnStart;

	// An unused discount is lost at the end of the turn
	q.onTurnEnd = @(__original) { function onTurnEnd()
	{
		__original();
		if (!this.m.NWM_IsDiscountReady)
			return;
		this.m.NWM_IsDiscountReady = false;
		this.getContainer().getActor().getSkills().update();
	}}.onTurnEnd;

	q.onCombatFinished = @(__original) { function onCombatFinished()
	{
		__original();
		this.NWM_reset();
	}}.onCombatFinished;
});
