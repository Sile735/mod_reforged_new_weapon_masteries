// Shared helpers first, then all hook files
::include("nwm/mace/mace_helpers.nut");
::includeFiles(::IO.enumerateFiles("nwm/mace/hooks"));
