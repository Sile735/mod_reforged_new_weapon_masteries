// T6 Ironbreaker - replaces Reforged's Deep Impact (same perk ID "perk.rf_deep_impact" and icon, so existing
// characters keep the perk; renamed in nwm/hammer/hooks/config/strings.nut).
//
// When your hammer hit fully breaks a heavy armor piece during your turn (::NWM.Hammer.isArmorBreak), your next
// Batter (not the Polehammer's), Destroy Armor, Demolish Armor, Shatter, Pummel or Split Shield this turn costs
// 3 AP less, deals 50% damage and builds 50% Fatigue (::NWM.Hammer.IronbreakerSkills). Once per turn.
// Two-handed hammers gain Pummel, and Shatter gets +5% chance to hit (hooks/skills/actives/hammer_skills.nut).
//
// States, all reset every turn:
//   NWM_IsBreakPending   - the attack in progress broke armor; becomes a ready discount once the attack is over
//   NWM_IsDiscountReady  - the next eligible skill is discounted (AP in onAfterUpdate, damage in onAnySkillUsed,
//                          Fatigue through FatigueCostMult). Used up by that skill, lost at the end of the turn.
//   NWM_IsUsedThisTurn   - the discount was already granted this turn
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
				text = ::Reforged.Mod.Tooltips.parseString("The next [$ $|Skill+hammer], [$ $|Skill+crush_armor], [$ $|Skill+demolish_armor_skill], [$ $|Skill+shatter_skill], [$ $|Skill+rf_pummel_skill] or [$ $|Skill+split_shield] this [turn|Concept.Turn] costs " + ::MSU.Text.colorPositive(::NWM.Hammer.IronbreakerAPDiscount) + " [Action Points|Concept.ActionPoints] less, deals " + ::MSU.Text.colorNegative(::Math.round(::NWM.Hammer.IronbreakerDamageMult * 100) + "%") + " damage and builds " + ::MSU.Text.colorPositive(::Math.round(::NWM.Hammer.IronbreakerFatigueMult * 100) + "%") + " [Fatigue|Concept.Fatigue]")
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

	// ---- Break detection. Only during this character's own turn, so breaks from attacks of opportunity
	// never carry a discount into the next turn. The break sound plays for every break, also after the discount
	// was used this turn.
	q.onTargetHit = @(__original) { function onTargetHit( _skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor )
	{
		__original(_skill, _targetEntity, _bodyPart, _damageInflictedHitpoints, _damageInflictedArmor);
		if (!::NWM.Hammer.isHammerAttack(_skill) || !::NWM.Hammer.isArmorBreak(_targetEntity, _bodyPart, _damageInflictedArmor))
			return;

		::NWM.Hammer.playArmorBreakSound(_targetEntity);

		if (!this.m.NWM_IsUsedThisTurn && ::Tactical.TurnSequenceBar.isActiveEntity(this.getContainer().getActor()))
			this.m.NWM_IsBreakPending = true;
	}}.onTargetHit;

	// After a skill use: first use up a ready discount (if this skill was discounted), then turn a break of this
	// attack into a ready discount. In this order the breaking attack never uses up its own discount.
	q.onAnySkillExecuted = @(__original) { function onAnySkillExecuted( _skill, _targetTile, _targetEntity, _forFree )
	{
		__original(_skill, _targetTile, _targetEntity, _forFree);
		local actor = this.getContainer().getActor();
		local changed = false;

		if (this.m.NWM_IsDiscountReady && ::NWM.Hammer.isIronbreakerSkill(_skill))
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
	q.onAnySkillUsed = @(__original) { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		__original(_skill, _targetEntity, _properties);
		if (this.m.NWM_IsDiscountReady && ::NWM.Hammer.isIronbreakerSkill(_skill))
			_properties.DamageTotalMult *= ::NWM.Hammer.IronbreakerDamageMult;
	}}.onAnySkillUsed;

	// ---- Reset

	q.NWM_reset <- function()
	{
		this.m.NWM_IsBreakPending = false;
		this.m.NWM_IsDiscountReady = false;
		this.m.NWM_IsUsedThisTurn = false;
	}

	q.onTurnStart = @(__original) { function onTurnStart()
	{
		__original();
		this.NWM_reset();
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
