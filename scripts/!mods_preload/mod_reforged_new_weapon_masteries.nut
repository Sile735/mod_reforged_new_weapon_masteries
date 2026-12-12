// Reforged New Weapon Masteries - preload / registration
// Reworks Reforged's weapon perk groups so that one-handed and two-handed weapons get different
// benefits from the same perks, and builds can sensibly take 1, 2 or all 3 perks of a group.
// Currently reworked: Mace (Concussive Strikes, Mace Mastery, Bone Breaker),
// Hammer (Rattle, Hammer Mastery, Ironbreaker - replaces Deep Impact),
// Dagger (Between the Ribs, Dagger Mastery, Swift Stabs + the new Swift Stab skill, Deathblow),
// Axe (Dismantle boosts Smash Shield) and
// Cleaver (Cleaver Mastery loses its extra Bleeding stack; Mauler: more Bleeding and its own injuries),
// Ranged (Hybridization moves to the Ranged Combat group and works with every ranged weapon),
// Throwing (new T3 perk Heavy Hand with the Heavy Throw skill).
// Also: Executioner counts every "Controlled" target (nwm/controlled.nut), not only stunned/netted/... ones.

::NWM <- {
	ID = "mod_reforged_new_weapon_masteries",
	Name = "Reforged New Weapon Masteries",
	Version = "0.4.21",	// keep in sync with the GitHub release tag
	GitHubURL = "https://github.com/Sile735/mod_reforged_new_weapon_masteries",
	// Functions pushed here run once when the first world is initialized, after Reforged (perk descriptions)
	FirstWorldInit = [],
	// Functions pushed here run after all hooks are applied, after Reforged created its perk groups
	AfterHooks = []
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
// Optional: load after Okrane's Nutty Balance if it is installed (ignored otherwise). Both replace Deathblow's bonus;
// NWM's version (every Controlled target) must be the one that stays.
queueLoadOrder.push(">mod_ONB");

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
	foreach (func in ::NWM.AfterHooks)
	{
		func();
	}
	delete ::NWM.AfterHooks;
}, ::Hooks.QueueBucket.AfterHooks);

::NWM.HooksMod.queue(queueLoadOrder, function() {
	foreach (func in ::NWM.FirstWorldInit)
	{
		func();
	}
	delete ::NWM.FirstWorldInit;
}, ::Hooks.QueueBucket.FirstWorldInit);
