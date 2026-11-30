// Mauler injury (only inflicted by Mauler, see nwm/cleaver/cleaver_helpers.nut): -1 to every attribute per 2 Bleeding
// stacks on the character (-5 at 10 stacks). Without Bleeding, e.g. after the battle, it has no effect and just heals.
// Built like vanilla's stat injuries (injured_shoulder_injury): no effect while fresh on characters that ignore fresh
// injuries, or on characters unaffected by injuries.
this.nwm_severe_lacerations_injury <- ::inherit("scripts/skills/injury/injury", {
	m = {},
	function create()
	{
		this.injury.create();
		this.m.ID = "injury.nwm_severe_lacerations";
		this.m.Name = "Severe Lacerations";
		this.m.Description = "Flesh hangs in ragged strips from a dozen deep gashes. Every movement pulls them open again, and the more they bleed, the weaker the body grows.";
		this.m.Type = this.m.Type | ::Const.SkillType.TemporaryInjury;
		this.m.DropIcon = "injury_icon_09";
		this.m.Icon = "ui/injury/injury_icon_09.png";
		this.m.IconMini = "injury_icon_09_mini";
		this.m.HealingTimeMin = 4;
		this.m.HealingTimeMax = 6;
		this.m.IsShownOnBody = true;
	}

	function getMalus()
	{
		return ::Math.floor(::NWM.Cleaver.SevereLacerationsPerStack * ::NWM.Cleaver.getBleedStacks(this.getContainer().getActor()));
	}

	function getTooltip()
	{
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
			}
		];

		ret.push({
			id = 6,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString("Every attribute loses " + ::MSU.Text.colorNegative(::Math.round(::NWM.Cleaver.SevereLacerationsPerStack * 10)) + " per " + ::MSU.Text.colorNegative(10) + " stacks of [$ $|Skill+bleeding_effect]. Currently:")
		});

		local malus = ::MSU.Text.colorNegative("-" + this.getMalus());
		foreach (i, entry in [
			["ui/icons/health.png", "Hitpoints"],
			["ui/icons/fatigue.png", "Maximum Fatigue"],
			["ui/icons/bravery.png", "Resolve"],
			["ui/icons/initiative.png", "Initiative"],
			["ui/icons/melee_skill.png", "Melee Skill"],
			["ui/icons/ranged_skill.png", "Ranged Skill"],
			["ui/icons/melee_defense.png", "Melee Defense"],
			["ui/icons/ranged_defense.png", "Ranged Defense"]
		])
		{
			ret.push({
				id = 7 + i,
				type = "text",
				icon = entry[0],
				text = malus + " " + entry[1]
			});
		}

		this.addTooltipHint(ret);
		return ret;
	}

	function onUpdate( _properties )
	{
		this.injury.onUpdate(_properties);

		if (!_properties.IsAffectedByInjuries || this.m.IsFresh && !_properties.IsAffectedByFreshInjuries)
			return;

		local malus = this.getMalus();
		if (malus <= 0)
			return;

		_properties.Hitpoints -= malus;
		_properties.Stamina -= malus;
		_properties.Bravery -= malus;
		_properties.Initiative -= malus;
		_properties.MeleeSkill -= malus;
		_properties.RangedSkill -= malus;
		_properties.MeleeDefense -= malus;
		_properties.RangedDefense -= malus;
	}
});
