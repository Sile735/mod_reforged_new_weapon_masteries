// In-game names of the fencing swords. Script files and IDs stay the same, only what the player reads changes.
//  - Reforged's two-handed fencing sword "Estoc" (rf_estoc) becomes the "Épée", so "Estoc" only names the base
//    game's two-handed dagger.
//  - The base game's one-handed "Fencing Sword" becomes the "Rapier".
// Named versions roll their own names, so only their descriptions mention the weapon.
//
// The Rapier also gets Reach 5 (Reforged: 4), the same as the Épée. The Named Rapier copies Reach from the base
// Fencing Sword (Modular Vanilla's BaseItemScript; Reforged adds Reach to the copied fields), so it gets it too.
::NWM.RapierReach <- 5;

::NWM.HooksMod.hook("scripts/items/weapons/rf_estoc", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.Name = "Épée";
	}}.create;
});

::NWM.HooksMod.hook("scripts/items/weapons/named/named_rf_estoc", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.Description = "A well-forged épée requires length and strength while remaining light enough to be quick and nimble in the hand. This blade is one of the finest examples you have ever laid eyes on.";
	}}.create;
});

::NWM.HooksMod.hook("scripts/items/weapons/fencing_sword", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.Name = "Rapier";
		this.m.Reach = ::NWM.RapierReach;
	}}.create;
});

::NWM.HooksMod.hook("scripts/items/weapons/named/named_fencing_sword", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.Description = "Crafting a proper rapier, both delicate and flexible, is no less difficult than wielding it. The smith that brought this particular weapon into existence must have been among the best in his trade.";
	}}.create;
});
