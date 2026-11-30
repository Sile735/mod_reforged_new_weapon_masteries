// Mauler injury (only inflicted by Mauler, see nwm/cleaver/cleaver_helpers.nut): -2% Melee Skill and Melee Defense
// per Bleeding stack on the character (-20% at 10 stacks, down to 0). Without Bleeding, e.g. after the battle, it
// has no effect and just heals.
// Built like vanilla's stat injuries (injured_shoulder_injury): no effect while fresh on characters that ignore fresh
// injuries, or on characters unaffected by injuries.
this.nwm_severed_collarbone_injury <- ::inherit("scripts/skills/injury/injury", {
	m = {},
	function create()
	{
		this.injury.create();
		this.m.ID = "injury.nwm_severed_collarbone";
		this.m.Name = "Severed Collarbone";
		this.m.Description = "A cleaver has hacked clean through the collarbone. The more blood is lost, the heavier the arm hangs, and every swing or parry grinds bone on bone.";
		this.m.Type = this.m.Type | ::Const.SkillType.TemporaryInjury;
		this.m.DropIcon = "injury_icon_15";
		this.m.Icon = "ui/injury/injury_icon_15.png";
		this.m.IconMini = "injury_icon_15_mini";
		this.m.HealingTimeMin = 5;
		this.m.HealingTimeMax = 7;
		this.m.IsShownOnBody = true;
	}

	// Melee Skill and Melee Defense multiplier from the current Bleeding stacks
	function getMult()
	{
		return ::Math.maxf(0.0, 1.0 - ::NWM.Cleaver.SeveredCollarbonePerStack * ::NWM.Cleaver.getBleedStacks(this.getContainer().getActor()));
	}

	function getTooltip()
	{
		local perStack = ::MSU.Text.colorNegative("-" + ::Math.round(::NWM.Cleaver.SeveredCollarbonePerStack * 100) + "%");
		local current = ::MSU.Text.colorNegative("-" + ::Math.round((1.0 - this.getMult()) * 100) + "%");
		local ret = [
			{
				id = 1,
				type = "title",
				text = this.getName()
			},
			{
				id = 2,
				type = "description",
				text = this.getDescription()
			},
			{
				id = 7,
				type = "text",
				icon = "ui/icons/melee_skill.png",
				text = ::Reforged.Mod.Tooltips.parseString(perStack + " Melee Skill and Melee Defense per stack of [$ $|Skill+bleeding_effect] (currently " + current + ")")
			}
		];
		this.addTooltipHint(ret);
		return ret;
	}

	function onUpdate( _properties )
	{
		this.injury.onUpdate(_properties);

		if (!_properties.IsAffectedByInjuries || this.m.IsFresh && !_properties.IsAffectedByFreshInjuries)
			return;

		local mult = this.getMult();
		_properties.MeleeSkillMult *= mult;
		_properties.MeleeDefenseMult *= mult;
	}
});
