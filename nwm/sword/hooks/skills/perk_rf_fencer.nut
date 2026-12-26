// Fencer is Reforged's Fencer (0.10.0), still granted by Sword Mastery while a fencing sword is wielded (below).
// The fencing swords themselves already give Sword Thrust, Lunge and Riposte 20% less Fatigue and Sword Thrust and
// Lunge +10% chance to hit, for every wielder (nwm/sword/hooks/skills/fencing_skills.nut). Fencer adds Reforged's
// bonuses on top of that without stacking them:
//  - 20% less Fatigue on the fencing sword's other skills (Skewer, Perforate ...)
//  - +10% chance to hit with Skewer (player characters, as in Reforged)
//  - Perforate and Passing Step: Reforged's own code, unchanged
// No more AP reduction for one-handed fencing swords or extra Lunge range for two-handed ones (NWM before 0.5.3).
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_fencer", function(q) {
	// One Perforate per weapon: Sword Mastery can grant Fencer while the weapon is being equipped, so both Fencer's
	// onAdded and the equip event may get here for the same weapon
	q.onEquip = @(__original) { function onEquip( _item )
	{
		if (_item.isItemType(::Const.Items.ItemType.Weapon))
		{
			foreach (s in _item.getSkills())
			{
				if (s.getID() == "actives.perforate")
					return;
			}
		}
		__original(_item);
	}}.onEquip;

	q.onAfterUpdate = @() { function onAfterUpdate( _properties )
	{
		if (!this.isEnabled())
			return;

		local weapon = this.getContainer().getActor().getMainhandItem();
		foreach (skill in weapon.getSkills())
		{
			if (::NWM.Sword.FencingSkills.find(skill.getID()) == null)
				skill.m.FatigueCostMult *= this.m.FatigueMult;
		}
	}}.onAfterUpdate;

	q.onAnySkillUsed = @() { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		if (!this.getContainer().getActor().isPlayerControlled() || !this.isEnabled())
			return;

		if (::NWM.Sword.FencerHitSkills.find(_skill.getID()) != null)
		{
			_properties.MeleeSkill += this.m.Bonus;
			_skill.m.HitChanceBonus += this.m.Bonus;
		}
	}}.onAnySkillUsed;
});

// Sword Mastery grants Fencer while a fencing sword is wielded
::NWM.HooksMod.hook("scripts/skills/perks/perk_mastery_sword", function(q) {
	q.onAdded = @(__original) { function onAdded()
	{
		__original();
		::NWM.Sword.syncGrantedFencer(this.getContainer().getActor());
	}}.onAdded;

	q.onRemoved = @(__original) { function onRemoved()
	{
		__original();
		local fencer = this.getContainer().getSkillByID("perk.rf_fencer");
		if (fencer != null && ::NWM.Sword.isGrantedFencer(fencer))
			::NWM.Sword.removeGrantedFencer(fencer);
	}}.onRemoved;

	q.onEquip <- function( _item )
	{
		::NWM.Sword.syncGrantedFencer(this.getContainer().getActor());
	}

	q.onUnequip <- function( _item )
	{
		::NWM.Sword.syncGrantedFencer(this.getContainer().getActor(), _item);
	}

	q.onCombatStarted <- function()
	{
		::NWM.Sword.syncGrantedFencer(this.getContainer().getActor());
	}

	// Safety net: every update removes a granted Fencer that no longer applies (never adds one, see syncGrantedFencer)
	q.onUpdate = @(__original) { function onUpdate( _properties )
	{
		__original(_properties);
		::NWM.Sword.syncGrantedFencer(this.getContainer().getActor(), null, false);
	}}.onUpdate;
});
