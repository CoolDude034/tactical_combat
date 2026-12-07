//=============================================================================
//
// Purpose: Mod-specific overrides to VScript on the server.
//			Put your own functions below!
//
//=============================================================================

IncludeScript("globals")
IncludeScript("global_entities")
IncludeScript("hooks")

function GetModName()
{
	return Mapbase.GetModName()
}
