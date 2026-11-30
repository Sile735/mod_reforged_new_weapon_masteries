// Mauler injury (only inflicted by Mauler, see nwm/cleaver/cleaver_helpers.nut): in combat, loses Hitpoints at the end
// of every turn and takes more damage from hits to the head, both scaling with the character's Bleeding stacks
// (1 Hitpoint and +20% at 10 stacks). Without Bleeding it has no effect.
// Built like vanilla's Cut Neck Vein (cut_throat_injury): the bleeding is always in effect, also on fresh injuries,
// and stops once the battle is over (IsShownOutOfCombat).
this.nwm_open_neck_wound_injury <- ::inherit("scripts/skills/injury/injury", {
	m = {
		LastRoundApplied = 0
	},
	function create()
	{
		this.injury.create();
		this.m.ID = "injury.nwm_open_neck_wound";
		this.m.Name = "Open Neck Wound";
		this.m.Description = "The side of the neck gapes open. The more the body bleeds, the faster it seeps, and one more blow near it could be the last.";
		this.m.KilledString = "Bled to death";
		this.m.Type = this.m.Type | ::Const.SkillType.TemporaryInjury;
		this.m.DropIcon = "injury_icon_30";
		this.m.Icon = "ui/injury/injury_icon_30.png";
		this.m.IconMini = "injury_icon_30_mini";
		this.m.HealingTimeMin = 3;
		this.m.HealingTimeMax = 5;
		this.m.IsShownOnHead = true;
		this.m.IsAlwaysInEffect = true;
	}

	function getBleedStacks()
	{
		return ::NWM.Cleaver.getBleedStacks(this.getContainer().getActor());
	}

	function getDamage()
	{
		return ::Math.round(::NWM.Cleaver.OpenNeckWoundDamagePerStack * this.getBleedStacks());
	}

	function getHeadMult()
	{
		return 1.0 + ::NWM.Cleaver.OpenNeckWoundHeadPerStack * this.getBleedStacks();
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

		if (!this.m.IsShownOutOfCombat)
		{
			ret.push({
				id = 7,
				type = "text",
				icon = "ui/icons/health.png",
				text = ::Reforged.Mod.Tooltips.parseString("Loses " + ::MSU.Text.colorNegative(::Math.round(::NWM.Cleaver.OpenNeckWoundDamagePerStack * 10)) + " [Hitpoint|Concept.Hitpoints] at the end of every [turn|Concept.Turn] per " + ::MSU.Text.colorNegative(10) + " stacks of [$ $|Skill+bleeding_effect] (currently " + ::MSU.Text.colorNegative(this.getDamage()) + ")")
			});
			ret.push({
				id = 8,
				type = "text",
				icon = "ui/icons/direct_damage.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("+" + ::Math.round(::NWM.Cleaver.OpenNeckWoundHeadPerStack * 100) + "%") + " damage taken from hits to the head per stack of [$ $|Skill+bleeding_effect] (currently " + ::MSU.Text.colorNegative("+" + ::Math.round((this.getHeadMult() - 1.0) * 100) + "%") + ")")
			});
		}

		this.addTooltipHint(ret);
		return ret;
	}

	// Same as Cut Neck Vein: once per round, at the end of the turn or when waiting
	function applyDamage()
	{
		if (this.m.IsShownOutOfCombat || this.m.LastRoundApplied == ::Time.getRound())
			return;

		local actor = this.getContainer().getActor();
		local damage = this.getDamage();
		if (!actor.isAlive() || actor.isDying() || damage <= 0)
			return;

		this.m.LastRoundApplied = ::Time.getRound();
		if (actor.isPlacedOnMap())
			this.spawnIcon("status_effect_01", actor.getTile());

		local hitInfo = clone ::Const.Tactical.HitInfo;
		hitInfo.DamageRegular = damage;
		hitInfo.DamageDirect = 1.0;
		hitInfo.BodyPart = ::Const.BodyPart.Body;
		hitInfo.BodyDamageMult = 1.0;
		hitInfo.FatalityChanceMult = 0.0;
		actor.onDamageReceived(actor, this, hitInfo);
	}

	function onTurnEnd()
	{
		this.applyDamage();
	}

	function onWaitTurn()
	{
		this.applyDamage();
	}

	function onBeforeDamageReceived( _attacker, _skill, _hitInfo, _properties )
	{
		if (!this.m.IsShownOutOfCombat && _hitInfo.BodyPart == ::Const.BodyPart.Head)
			_properties.DamageReceivedTotalMult *= this.getHeadMult();
	}
});
