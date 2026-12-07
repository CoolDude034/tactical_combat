//=============================================================================
//
// Purpose: Mod-specific overrides to VScript on the client.
//			Put your own functions below!
//
//=============================================================================

getconsttable().PROP_COMBINEBALL_CLASSNAME <- IsWindows() ? "class C_PropCombineBall" : "17C_PropCombineBall";
IncludeScript("combineball_dlight")


function GetModName()
{
	return Mapbase.GetModName()
}
