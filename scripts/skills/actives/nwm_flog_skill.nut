// Flog - granted by Mauler (nwm/cleaver/hooks/skills/perks/perk_rf_mauler.nut) to every whip.
//
// Lash one of your own brothers: FlogDamageMin-Max damage that ignores armor, FlogBleedStacks stacks of Bleeding
// (unless immune; no minimum damage needed; they never trigger Bleeding's negative morale check), and a positive morale check straight to Steady
// with FlogMoraleResolveMult of the user's Resolve as a bonus.
// Its own skill (not the Manhunters' Crack the Whip), so it can be tuned on its own: all numbers in ::NWM.Cleaver.
// Borrows the vanilla Crack the Whip icon and sounds.
this.nwm_flog_skill <- ::inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "actives.nwm_flog";
		this.m.Name = "Flog";
		this.m.Description = "A sharp lash to remind a wavering brother why he signed on. It stings, it bleeds, and it works.";
		this.m.KilledString = "Flogged to death";
		this.m.Icon = "skills/active_214.png";
		this.m.IconDisabled = "skills/active_214_sw.png";
		this.m.Overlay = "active_214";
		this.m.SoundOnUse = [
			"sounds/combat/dlc6/whip_slave_01.wav",
			"sounds/combat/dlc6/whip_slave_02.wav",
			"sounds/combat/dlc6/whip_slave_03.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.Any;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = true;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsVisibleTileNeeded = true;
		this.m.ActionPointCost = ::NWM.Cleaver.FlogAPCost;
		this.m.FatigueCost = ::NWM.Cleaver.FlogFatigueCost;
		this.m.MinRange = 1;
		this.m.MaxRange = ::NWM.Cleaver.FlogMaxRange;
	}

	function getTooltip()
	{
		local C = ::NWM.Cleaver;
		local ret = this.getDefaultUtilityTooltip();
		ret.extend([
			{
				id = 6,
				type = "text",
				icon = "ui/icons/regular_damage.png",
				text = "Inflicts " + ::MSU.Text.colorDamage(C.FlogDamageMin) + " - " + ::MSU.Text.colorDamage(C.FlogDamageMax) + " damage that ignores armor to one of your brothers"
			},
			{
				id = 7,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Inflicts " + ::MSU.Text.colorNegative(C.FlogBleedStacks) + " " + (C.FlogBleedStacks == 1 ? "stack" : "stacks") + " of [$ $|Skill+bleeding_effect], which never cause a [morale check|Concept.Morale]")
			},
			{
				id = 8,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("If the target\'s [morale|Concept.Morale] is below Steady, it gets a [morale check|Concept.Morale] to rise to Steady with " + ::MSU.Text.colorPositive("+" + this.getMoraleBonus()) + " bonus (" + ::Math.round(C.FlogMoraleResolveMult * 100) + "% of your [Resolve|Concept.Bravery])")
			}
		]);
		return ret;
	}

	function getMoraleBonus()
	{
		return ::Math.floor(this.getContainer().getActor().getBravery() * ::NWM.Cleaver.FlogMoraleResolveMult);
	}

	// Your own brothers only
	function onVerifyTarget( _originTile, _targetTile )
	{
		if (!this.skill.onVerifyTarget(_originTile, _targetTile))
			return false;

		local target = _targetTile.getEntity();
		local user = this.getContainer().getActor();
		return ::isKindOf(target, "player") && target.getFaction() == user.getFaction() && target.getID() != user.getID();
	}

	// Adds the Bleeding stacks without triggering Reforged's "3+ stacks in one turn" negative morale check,
	// and without counting them toward that check for later bleeds this turn.
	function addBleeding( _target, _stacks )
	{
		local skills = _target.getSkills();
		local bleed = skills.getSkillByID("effects.bleeding");
		local prevStacksThisTurn = 0;

		if (bleed == null)
		{
			skills.add(::new("scripts/skills/effects/bleeding_effect"));
			bleed = skills.getSkillByID("effects.bleeding");
			_stacks--;
		}
		else if ("StacksThisTurn" in bleed.m)
		{
			prevStacksThisTurn = bleed.m.StacksThisTurn;
		}

		if (bleed == null || !("StacksForMoraleCheck" in bleed.m))
		{
			// No Reforged stack tracking: nothing to guard
			for (local i = 0; i < _stacks && _target.isAlive(); i++)
				skills.add(::new("scripts/skills/effects/bleeding_effect"));
			return;
		}

		local threshold = bleed.m.StacksForMoraleCheck;
		bleed.m.StacksForMoraleCheck = 100000;
		for (local i = 0; i < _stacks && _target.isAlive(); i++)
			skills.add(::new("scripts/skills/effects/bleeding_effect"));
		bleed.m.StacksForMoraleCheck = threshold;
		bleed.m.StacksThisTurn = prevStacksThisTurn;
	}

	function onUse( _user, _targetTile )
	{
		local C = ::NWM.Cleaver;
		local t = _targetTile.getEntity();
		local hitInfo = clone ::Const.Tactical.HitInfo;
		hitInfo.DamageRegular = ::Math.rand(C.FlogDamageMin, C.FlogDamageMax);
		hitInfo.DamageDirect = 1.0;
		hitInfo.BodyPart = ::Const.BodyPart.Body;
		hitInfo.BodyDamageMult = 1.0;
		hitInfo.FatalityChanceMult = 0.0;
		t.onDamageReceived(_user, this, hitInfo);

		if (!t.isAlive() || t.isDying())
			return true;

		if (!t.getCurrentProperties().IsImmuneToBleeding)
			this.addBleeding(t, C.FlogBleedStacks);

		// Positive morale check straight to Steady (from any lower state, Fleeing included)
		if (t.isAlive() && !t.isDying() && t.getMoraleState() < ::Const.MoraleState.Steady)
			t.checkMorale(::Const.MoraleState.Steady - t.getMoraleState(), this.getMoraleBonus(), ::Const.MoraleCheckType.Default, "active_214");

		return true;
	}
});
