// Mauler injury (only inflicted by Mauler, see nwm/cleaver/cleaver_helpers.nut): in combat, loses 1 Hitpoint at the end
// of every turn and takes 20% more damage from hits to the head.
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
		this.m.Description = "The side of the neck gapes open. It keeps seeping blood, and one more blow near it could be the last.";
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
				text = ::Reforged.Mod.Tooltips.parseString("Loses " + ::MSU.Text.colorNegative(::NWM.Cleaver.OpenNeckWoundDamage) + " [Hitpoint|Concept.Hitpoints] at the end of every [turn|Concept.Turn]")
			});
			ret.push({
				id = 8,
				type = "text",
				icon = "ui/icons/direct_damage.png",
				text = ::MSU.Text.colorNegative("+" + ::Math.round((::NWM.Cleaver.OpenNeckWoundHeadMult - 1.0) * 100) + "%") + " damage taken from hits to the head"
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
		if (!actor.isAlive() || actor.isDying())
			return;

		this.m.LastRoundApplied = ::Time.getRound();
		if (actor.isPlacedOnMap())
			this.spawnIcon("status_effect_01", actor.getTile());

		local hitInfo = clone ::Const.Tactical.HitInfo;
		hitInfo.DamageRegular = ::NWM.Cleaver.OpenNeckWoundDamage;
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
			_properties.DamageReceivedTotalMult *= ::NWM.Cleaver.OpenNeckWoundHeadMult;
	}
});
