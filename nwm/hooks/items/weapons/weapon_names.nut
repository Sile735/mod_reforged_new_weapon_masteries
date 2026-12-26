// In-game names of the fencing swords. Script files and IDs stay the same, only what the player reads changes.
//  - The base game's one-handed "Fencing Sword" becomes the "Rapier".
// Named versions roll their own names, so only their descriptions mention the weapon.
// (Reforged 0.10.0 removed its own two-handed fencing sword rf_estoc, which NWM called the "Épée": the base game's
// Estoc is now Reforged's two-handed fencing sword, so there is only one "Estoc" and it keeps its name.)
//
// The Rapier also gets Reach 5 (Reforged: 4), the same as the Estoc. The Named Rapier copies Reach from the base
// Fencing Sword (Modular Vanilla's BaseItemScript; Reforged adds Reach to the copied fields), so it gets it too.
::NWM.RapierReach <- 5;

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
