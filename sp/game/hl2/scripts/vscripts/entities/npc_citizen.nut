function IsD3C1703_PlazaTakeOverRebel()
{
	if ( self.GetName() == "Plaza_takeover_cit_1" ) return true
	if ( self.GetName() == "Plaza_takeover_cit_2" ) return true
	if ( self.GetName() == "Plaza_takeover_cit_3" ) return true
	return false
}

function OnPostSpawn()
{
	if (self.GetCitizenType() == 3)
	{
		EntFireByHandle(self, "SetSpeedModifier", "1.25", 0.00, null, null)
		EntFireByHandle(self, "MakeRegularAlly", "", 0.00, null, null)
		EntFireByHandle(self, "SetDamageFilter", "", 0.00, null, null)
		EntFireByHandle(self, "DisableWeaponPickup", "", 0.00, null, null)
		EntFireByHandle(self, "ClearAllOutputs", "", 0.00, null, null)
		
		if ( GetMapName() == "d3_c17_03" && IsD3C1703_PlazaTakeOverRebel() )
		{
			self.AddOutput("OnFoundPlayer", "logic_open_doors", "Trigger", "", 0.0, -1)
		}
		
		//self.SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	}
}

function Update()
{
//	if (self.GetCitizenType() == 3)
//	{
//		local Dist=(self.GetLocalOrigin()-Entities.GetLocalPlayer().GetLocalOrigin()).Length()/32.0
//		if (Dist>=31.25) { //32.0 * 32.0
//			self.SetLocalOrigin(player.GetLocalOrigin())
//		}
//	}
	
	return -1
}

function OnDeath()
{
	return ::OnKilledEnemy(self)
}