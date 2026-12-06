if (SERVER_DLL) {
	IncludeScript("globals")
	IncludeScript("global_entities")
	IncludeScript("hooks")
	
	EntFire("worldspawn", "CallScriptFunction", "DelayMapSpawn", 3.0, null, null);
	
	function DelayMapSpawn()
	{
		local mapName = GetMapName()
		
		EntFire("trigger_autosave", "Kill")
		
		try
		{
			IncludeScript("map_addons/" + mapName)
		}
		catch(exception)
		{
		}
	}
}
if (CLIENT_DLL) {
	getconsttable().PROP_COMBINEBALL_CLASSNAME <- IsWindows() ? "class C_PropCombineBall" : "17C_PropCombineBall";
	IncludeScript("combineball_dlight")
}