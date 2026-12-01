// ---- Cheap Trick (Reforged, Knave group): the skill builds 5 Fatigue instead of 10 (still 0 AP).
// Applies to everyone with the perk, including Reforged's enemies that have it (Assassin, Highwayman, Outlaw, Vandal).
::NWM.CheapTrickFatigueCost <- 5;

::NWM.HooksMod.hook("scripts/skills/actives/rf_cheap_trick_skill", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.FatigueCost = ::NWM.CheapTrickFatigueCost;
	}}.create;
});
