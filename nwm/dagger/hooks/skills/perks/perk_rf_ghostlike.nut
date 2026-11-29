// Ghostlike (Knave): a dash - Swift Stab or Lunge - counts as movement, so the strike that follows the dash already
// gets Ghostlike's bonus against a surrounded enemy (+25% damage, +20% damage ignoring armor).
//
// Ghostlike marks the surrounded enemies next to you in onMovementFinished, and clears its marks in
// onMovementStarted. A dash is a teleport, and the order in which the game fires these events around the teleport
// callback (where the strike happens) cannot be seen from the scripts. So the dash skills call NWM_onDashLanded
// before their strike (via ::NWM.Dagger.onDashLanded), and the game's own onMovementFinished for that same landing
// tile is skipped afterwards, so no enemy is ever marked twice (which would give the bonus to a second attack).
// The dash back (or a Spearwall push-back) is a new movement and clears the marks as usual.
::NWM.HooksMod.hook("scripts/skills/perks/perk_rf_ghostlike", function(q) {
	q.m.NWM_DashTile <- null;	// landing tile already handled by NWM_onDashLanded, until the next movement starts

	q.NWM_onDashLanded <- function()
	{
		local actor = this.getContainer().getActor();
		this.m.NWM_DashTile = null;
		this.m.Enemies.clear();
		this.onMovementFinished();	// Ghostlike's own check (armor weight, weapon Reach, surrounded neighbours)
		this.m.NWM_DashTile = actor.getTile();
	}

	q.onMovementStarted = @(__original) { function onMovementStarted( _tile, _numTiles )
	{
		this.m.NWM_DashTile = null;
		__original(_tile, _numTiles);
	}}.onMovementStarted;

	q.onMovementFinished = @(__original) { function onMovementFinished()
	{
		local dashTile = this.m.NWM_DashTile;
		if (dashTile != null && this.getContainer().getActor().getTile().isSameTileAs(dashTile))
			return;	// this landing was already handled by NWM_onDashLanded
		__original();
	}}.onMovementFinished;

	q.onCombatFinished = @(__original) { function onCombatFinished()
	{
		__original();
		this.m.NWM_DashTile = null;
	}}.onCombatFinished;
});
