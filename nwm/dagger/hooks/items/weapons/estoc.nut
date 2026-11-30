// Estoc (base game): a two-handed dagger with Stab, Perforate and Skewer. It also gets Swift Stab, without needing
// the Swift Stabs perk.
//
// Swift Stab is an ordinary dagger attack, so every dagger perk works with it as with any other Estoc attack:
// Dagger Mastery (less Fatigue, ignores Reach Advantage), Swift Stabs (1 AP less against the enemy you just hit),
// Ghostlike (the dash counts as movement). The perk leaves the Estoc's Swift Stab alone (hasNativeSwiftStab).
//
// The Named Estoc runs this same onEquip with itself as `this` (Modular Vanilla's BaseItemScript, set by Reforged),
// so it gets Swift Stab with its own armor penetration.
::NWM.HooksMod.hook("scripts/items/weapons/estoc", function(q) {
	q.onEquip = @(__original) { function onEquip()
	{
		__original();
		::NWM.Dagger.addSwiftStab(this);
	}}.onEquip;
});
