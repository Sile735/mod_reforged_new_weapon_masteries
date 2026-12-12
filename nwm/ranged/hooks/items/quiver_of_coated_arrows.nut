// Bloodletter's Reach (legendary quiver): a bigger quiver that holds 20 arrows instead of 10.
// Old saves pick up the new maximum too, and the quiver refills to it after a battle.
// Icon: vanilla's quiver_05 art, the quiver scaled up with two more arrows in it.
::NWM.HooksMod.hook("scripts/items/ammo/legendary/quiver_of_coated_arrows", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.Ammo = 20;
		this.m.AmmoMax = 20;
		this.m.Icon = "ammo/nwm_bloodletters_reach.png";
		this.m.IconEmpty = "ammo/nwm_bloodletters_reach_empty.png";
	}}.create;
});
