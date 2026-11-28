// Shared helpers first, then all hook files
::include("nwm/controlled.nut");
::include("nwm/mace/mace_helpers.nut");
::includeFiles(::IO.enumerateFiles("nwm/hooks"));		// perks not tied to one weapon (Executioner)
::includeFiles(::IO.enumerateFiles("nwm/mace/hooks"));
