// Crack the Whip - granted by Mauler (nwm/cleaver/hooks/skills/perks/perk_rf_mauler.nut) to every whip.
//
// The Manhunters' Crack the Whip (vanilla whip_slave_skill), usable on any of your own brothers instead of only
// on indebted: 1-3 damage that ignores armor, and morale back to Steady if it is lower. No Whipped buff.
// Also makes the brother bleed (::NWM.Cleaver.CrackTheWhipBleedStacks stacks of Bleeding, unless immune).
// Same cost and range as the vanilla skill: 4 AP, 10 Fatigue, 1-3 tiles.
this.nwm_crack_the_whip_skill <- ::inherit("scripts/skills/actives/whip_slave_skill", {
	m = {},

	function create()
	{
		this.whip_slave_skill.create();
		this.m.ID = "actives.nwm_crack_the_whip";
		this.m.Description = "A sharp lash to remind a wavering brother why he signed on. It stings, it bleeds, and it works.";
		this.m.IsSerialized = false;
	}

	function getTooltip()
	{
		local ret = this.getDefaultUtilityTooltip();
		ret.extend([
			{
				id = 6,
				type = "text",
				icon = "ui/icons/regular_damage.png",
				text = "Inflicts " + ::MSU.Text.colorDamage(1) + " - " + ::MSU.Text.colorDamage(3) + " damage that ignores armor to one of your brothers"
			},
			{
				id = 7,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Resets the target\'s [morale|Concept.Morale] to Steady if it is lower")
			},
			{
				id = 8,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Inflicts " + ::MSU.Text.colorNegative(::NWM.Cleaver.CrackTheWhipBleedStacks) + " " + (::NWM.Cleaver.CrackTheWhipBleedStacks == 1 ? "stack" : "stacks") + " of [$ $|Skill+bleeding_effect]")
			}
		]);
		return ret;
	}

	function isUsable()
	{
		return this.skill.isUsable();
	}

	// Any of your own brothers, not only indebted
	function onVerifyTarget( _originTile, _targetTile )
	{
		if (!this.skill.onVerifyTarget(_originTile, _targetTile))
			return false;

		local target = _targetTile.getEntity();
		local user = this.getContainer().getActor();
		return ::isKindOf(target, "player") && target.getFaction() == user.getFaction() && target.getID() != user.getID();
	}

	function onUse( _user, _targetTile )
	{
		local t = _targetTile.getEntity();
		local hitInfo = clone ::Const.Tactical.HitInfo;
		hitInfo.DamageRegular = ::Math.rand(1, 3);
		hitInfo.DamageDirect = 1.0;
		hitInfo.BodyPart = ::Const.BodyPart.Body;
		hitInfo.BodyDamageMult = 1.0;
		hitInfo.FatalityChanceMult = 0.0;
		t.onDamageReceived(_user, this, hitInfo);

		if (!t.isAlive() || t.isDying())
			return true;

		if (!t.getCurrentProperties().IsImmuneToBleeding)
		{
			for (local i = 0; i < ::NWM.Cleaver.CrackTheWhipBleedStacks; i++)
			{
				if (!t.isAlive())
					break;
				t.getSkills().add(::new("scripts/skills/effects/bleeding_effect"));
			}
		}

		if (t.isAlive() && t.getMoraleState() < ::Const.MoraleState.Steady)
			t.setMoraleState(::Const.MoraleState.Steady);

		return true;
	}
});
