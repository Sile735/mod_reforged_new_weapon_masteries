// Shared systems and helpers first, then all hook files
::include("nwm/controlled.nut");
::include("nwm/cost_target.nut");		// target-dependent skill costs, used by the Mace and Dagger perks
::include("nwm/mace/mace_helpers.nut");
::include("nwm/hammer/hammer_helpers.nut");
::include("nwm/dagger/dagger_helpers.nut");
::include("nwm/axe/axe_helpers.nut");
::include("nwm/cleaver/cleaver_helpers.nut");
::include("nwm/ranged/ranged_helpers.nut");
::include("nwm/throwing/throwing_helpers.nut");
::include("nwm/sword/sword_helpers.nut");
::include("nwm/reach_mastery.nut");		// per-class 2-tile AP discount of the reach masteries
::includeFiles(::IO.enumerateFiles("nwm/hooks"));		// perks not tied to one weapon (Executioner)
::includeFiles(::IO.enumerateFiles("nwm/mace/hooks"));
::includeFiles(::IO.enumerateFiles("nwm/hammer/hooks"));
::includeFiles(::IO.enumerateFiles("nwm/dagger/hooks"));
::includeFiles(::IO.enumerateFiles("nwm/axe/hooks"));
::includeFiles(::IO.enumerateFiles("nwm/cleaver/hooks"));
::includeFiles(::IO.enumerateFiles("nwm/ranged/hooks"));
::includeFiles(::IO.enumerateFiles("nwm/throwing/hooks"));
::includeFiles(::IO.enumerateFiles("nwm/sword/hooks"));
