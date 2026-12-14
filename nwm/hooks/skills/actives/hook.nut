// ---- Hook (Billhook, named and artifact Billhooks, Hooked Blade): can also pull your own allies.
// An ally is always hooked (no hit roll), pulled next to you and Staggered, and never takes damage
// (not even from being pulled down several levels). Only for player-controlled users, so the AI never hooks its own side.
::NWM.HooksMod.hook("scripts/skills/actives/hook", function(q) {
	q.nwm_isAllyTarget <- { function nwm_isAllyTarget( _target )
	{
		local user = this.getContainer().getActor();
		return _target != null && user.isPlayerControlled() && _target.getID() != user.getID() && user.isAlliedWith(_target);
	}}.nwm_isAllyTarget;

	q.getTooltip = @(__original) { function getTooltip()
	{
		local ret = __original();
		ret.push({
			id = 8,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString("Can also pull an ally, who is always hooked and [staggered|Skill+staggered_effect] but takes no damage")
		});
		return ret;
	}}.getTooltip;

	// The base check refuses allies for attack skills, so lift that for an ally target only
	q.onVerifyTarget = @(__original) { function onVerifyTarget( _originTile, _targetTile )
	{
		if (_targetTile.IsEmpty || !this.nwm_isAllyTarget(_targetTile.getEntity()))
			return __original(_originTile, _targetTile);

		this.m.IsAttack = false;
		local ret = __original(_originTile, _targetTile);
		this.m.IsAttack = true;
		return ret;
	}}.onVerifyTarget;

	q.getHitchance = @(__original) { function getHitchance( _targetEntity )
	{
		if (this.nwm_isAllyTarget(_targetEntity))
			return 100;
		return __original(_targetEntity);
	}}.getHitchance;

	q.onUse = @(__original) { function onUse( _user, _targetTile )
	{
		local target = _targetTile.getEntity();
		if (!this.nwm_isAllyTarget(target))
			return __original(_user, _targetTile);

		local pullToTile = this.getPulledToTile(_user.getTile(), _targetTile);
		if (pullToTile == null || target.getCurrentProperties().IsImmuneToKnockBackAndGrab)
			return false;

		if (!_user.isHiddenToPlayer() && pullToTile.IsVisibleForPlayer)
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " hooks in " + ::Const.UI.getColorizedEntityName(target));

		local skills = target.getSkills();
		skills.removeByID("effects.shieldwall");
		skills.removeByID("effects.spearwall");
		skills.removeByID("effects.riposte");

		if (this.m.SoundOnHit.len() != 0)
			::Sound.play(this.m.SoundOnHit[::Math.rand(0, this.m.SoundOnHit.len() - 1)], ::Const.Sound.Volume.Skill, _user.getPos());

		skills.add(::new("scripts/skills/effects/staggered_effect"));
		if (!_user.isHiddenToPlayer() && _targetTile.IsVisibleForPlayer)
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " has staggered " + ::Const.UI.getColorizedEntityName(target) + " for one turn");

		// No fall damage for allies
		target.setCurrentMovementType(::Const.Tactical.MovementType.Involuntary);
		local tag = {
			Attacker = _user,
			Skill = this,
			HitInfo = clone ::Const.Tactical.HitInfo
		};
		::Tactical.getNavigator().teleport(target, pullToTile, this.onHookingComplete, tag, true);
		return true;
	}}.onUse;
});
