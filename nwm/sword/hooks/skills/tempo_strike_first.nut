// Tempo rider - Strike First (see nwm/sword/sword_helpers.nut).
// Hooked at the start of use(), before the attacker pays for the skill and before MSU's skill events run: if the
// riposting character's free attack kills the attacker, the skill is simply never used. Vanilla's AI already checks
// whether its character is still alive after using a skill.
::NWM.HooksMod.hook("scripts/skills/skill", function(q) {
	q.use = @(__original) { function use( _targetTile, _forFree = false )
	{
		if (::NWM.Sword.tryStrikeFirst(this, _targetTile, _forFree))
		{
			local user = this.getContainer() == null ? null : this.getContainer().getActor();
			if (::MSU.isNull(user) || !user.isAlive() || user.isDying() || !user.isPlacedOnMap())
				return false;
		}
		return __original(_targetTile, _forFree);
	}}.use;
});
