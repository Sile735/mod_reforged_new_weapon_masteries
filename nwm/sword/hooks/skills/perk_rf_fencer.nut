// Fencer keeps only its weapon-specific riders; its 20% less Fatigue and +10% chance to hit moved onto the fencing
// swords themselves (nwm/sword/hooks/skills/fencing_skills.nut), and Passing Step no longer needs it.
//  - one-handed fencing sword: its skills cost 1 AP less
//  - two-handed fencing sword: Lunge reaches 1 tile further
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_fencer", function(q) {
	q.onUpdate = @() { function onUpdate( _properties )
	{
	}}.onUpdate;

	q.onAfterUpdate = @() { function onAfterUpdate( _properties )
	{
		if (!this.isEnabled())
			return;

		local weapon = this.getContainer().getActor().getMainhandItem();
		foreach (skill in weapon.getSkills())
		{
			if (weapon.isItemType(::Const.Items.ItemType.OneHanded))
			{
				skill.m.ActionPointCost -= 1;
			}
			else if (skill.getID() == "actives.lunge")
			{
				skill.m.MaxRange += 1;
				skill.m.Description = "A swift lunge towards a target up to 3 tiles away, followed by a precise thrusting attack to catch them unprepared. The faster you are, the more damage you do.";
			}
		}
	}}.onAfterUpdate;

	q.onAnySkillUsed = @() { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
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
