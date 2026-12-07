if (SERVER_DLL) {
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