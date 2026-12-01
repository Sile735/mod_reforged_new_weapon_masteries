// Reforged New Weapon Masteries - preload / registration
// Reworks Reforged's weapon perk groups so that one-handed and two-handed weapons get different
// benefits from the same perks, and builds can sensibly take 1, 2 or all 3 perks of a group.
// Currently reworked: Mace (Concussive Strikes, Mace Mastery, Bone Breaker),
// Hammer (Rattle, Hammer Mastery, Ironbreaker - replaces Deep Impact),
// Dagger (Between the Ribs, Dagger Mastery, Swift Stabs + the new Swift Stab skill, Deathblow),
// Axe (Dismantle boosts Smash Shield) and
// Cleaver (Cleaver Mastery loses its extra Bleeding stack; Mauler: more Bleeding and its own injuries).
// Also: Executioner counts every "Controlled" target (nwm/controlled.nut), not only stunned/netted/... ones.

::NWM <- {
	ID = "mod_reforged_new_weapon_masteries",
	Name = "Reforged New Weapon Masteries",
	Version = "0.3.10",	// keep in sync with the GitHub release tag
	GitHubURL = "https://github.com/Sile735/mod_reforged_new_weapon_masteries",
	// Functions pushed here run once when the first world is initialized, after Reforged (perk descriptions)
	FirstWorldInit = []
};

local requiredMods = [
	"mod_msu",
	"mod_reforged >= 0.9.0",
	"mod_dynamic_perks",
	"mod_upd"
];

::NWM.HooksMod <- ::Hooks.register(::NWM.ID, ::NWM.Version, ::NWM.Name);
::NWM.HooksMod.require(requiredMods);

// ">" = load AFTER these mods. Version constraints are stripped down to the mod ID.
local queueLoadOrder = [];
foreach (requirement in requiredMods)
{
	local idx = requirement.find(" ");
	queueLoadOrder.push(">" + (idx == null ? requirement : requirement.slice(0, idx)));
}

::NWM.HooksMod.queue(queueLoadOrder, function() {
	::NWM.Mod <- ::MSU.Class.Mod(::NWM.ID, ::NWM.Version, ::NWM.Name);

	// In-game "new version available" notification via MSU
	::NWM.Mod.Registry.addModSource(::MSU.System.Registry.ModSourceDomain.GitHub, ::NWM.GitHubURL);
	::NWM.Mod.Registry.setUpdateSource(::MSU.System.Registry.ModSourceDomain.GitHub);
});

// Hooks in the Late bucket so they replace Reforged's perk behavior after Reforged applied its own hooks
::NWM.HooksMod.queue(queueLoadOrder, function() {
	::include("nwm/load.nut");
}, ::Hooks.QueueBucket.Late);

::NWM.HooksMod.queue(queueLoadOrder, function() {
	foreach (func in ::NWM.FirstWorldInit)
	{
		func();
	}
	delete ::NWM.FirstWorldInit;
}, ::Hooks.QueueBucket.FirstWorldInit);
