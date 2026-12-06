// base_combine.nut
// Handles both metro cops and soldiers, including unique enemies like unarmored cops and elite police

const SF_METROPOLICE_ARREST_ENEMY = 2097152
const MEDIC_HEAL_RANGE = 128.0
const ELITE_COP_HEALTH = 150

m_propaneTank <- null
m_bPropaneHit <- false
m_bHasThrownSmokeGrenade <- false

if ( self.GetName().len() == 0 )
{
	self.SetName( UniqueString() )
}

function SpawnPropaneTank()
{
	local config =
	{
		targetname = self.GetName() + "_propane",
		model = "models/props_junk/propane_tank001a.mdl",
		origin = self.GetLocalOrigin(),
		health = "10",
		max_health = "10",
		physdamagescale = "0",
		spawnflags = 4 + 512 + 8388608
	}
	
	m_propaneTank = SpawnEntityFromTable("prop_physics", config)
	
	if (m_propaneTank) {
		m_propaneTank.SetParent(self, "eyes")
		m_propaneTank.SetLocalOrigin(Vector(-16, 0, -18))
		m_propaneTank.AddOutput("OnTakeDamage", "!self", "Ignite", "", 0.0, -1)
		m_propaneTank.AddOutput("OnTakeDamage", self.GetName(), "CallScriptFunction", "GruntPropanePanic", 0.0, -1)
		m_propaneTank.AddOutput("OnBreak", self.GetName(), "SetHealth", "0", 0.0, -1)
	}
}

function IsEliteCop()
{
	//if ( startswith(GetMapName(), "d3_c17_") ) return true
	if ( GetMapName() == "d3_c17_05" && self.GetName() == "garrison_cop_1" ) return false
	if ( GetMapName() == "d3_c17_05" && self.GetName() == "garrison_cop_2" ) return false
	if ( GetMapName() == "d3_c17_05" && startswith(self.GetName(), "garrison_3nd_floor_") && RandomInt(0,1) == 0 ) return false
	return false
}

function IsOfficeCop()
{
	if ( true ) return false
	if ( GetMapName() == "d3_c17_05" && self.GetName() == "outpost_room_1_cop_1" ) return true
	if ( GetMapName() == "d3_c17_05" && self.GetName() == "outpost_room_1_cop_2" ) return true
	if ( GetMapName() == "d3_c17_07" && self.GetName() == "first_cop" ) return true
	if ( GetMapName() == "d3_c17_05" && self.GetName() == "garrison_cop_1" ) return false
	if ( GetMapName() == "d3_c17_05" && self.GetName() == "garrison_cop_2" ) return false
	if ( GetMapName() == "d3_c17_05" && startswith(self.GetName(), "garrison_2nd_floor_") ) return true
	return false
}

function IsOTA()
{
	if ( self.GetClassname() == "npc_metropolice" && self.GetName() == "arrest_police_1" ) return false
	if ( self.GetClassname() == "npc_metropolice" && self.GetName() == "arrest_police_2" ) return false
	if ( self.GetClassname() == "npc_metropolice" && self.GetName() == "beat_cop1" ) return false
	if ( self.GetClassname() == "npc_metropolice" && self.GetName() == "stairscop" ) return false
	return ( self.GetClassname() == "npc_combine_s" || ::m_bMandetoryAugmentation )
}

function IsMetroCop()
{
	return ( self.GetClassname() == "npc_metropolice" )
}

function GruntPropanePanic()
{
	if (m_bPropaneHit) return
	m_bPropaneHit = true
}

function NPC_TranslateActivity()
{
	if ( IsGrunt() && m_bPropaneHit )
	{
		return "ACT_COMBINE_BUGBAIT"
	}
	
	return -1
}

function NPC_TranslateSchedule()
{
	if ( IsGrunt() && m_bPropaneHit )
	{
		return "SCHED_NONE"
	}
	
	return -1
}

if ( IsOfficeCop() )
{
	local shouldRandomizeAppearance = true
	if ( GetMapName() == "d3_c17_05" && self.GetName() == "outpost_room_1_cop_1" ) { shouldRandomizeAppearance = false }
	if ( GetMapName() == "d3_c17_05" && self.GetName() == "outpost_room_1_cop_2" ) { shouldRandomizeAppearance = false }
	
	if (shouldRandomizeAppearance) {
		IncludeScript("entities/base_random")
		m_GroupType <- "combine"
	}
	else {
		function Precache()
		{
			switch(self.GetName())
			{
				case "outpost_room_1_cop_1":
					PrecacheModel("models/humans/combine/male_05.mdl", true)
					self.SetModel("models/humans/combine/male_05.mdl")
					break;
				case "outpost_room_1_cop_2":
					PrecacheModel("models/humans/combine/female_01.mdl", true)
					self.SetModel("models/humans/combine/female_01.mdl")
					break;
				default:
					break;
			}
		}
	}
}
else if ( IsEliteCop() )
{

	function Precache()
	{
		//PrecacheModel("models/police_elite.mdl", true)
		//self.SetModel("models/police_elite.mdl")
	}

}
else if ( IsOTA() )
{

	function Precache()
	{
		if ( startswith(GetMapName(), "d2_coast_") && GetMapName() != "d2_coast_12" )
		{
			//PrecacheModel("models/combine_soldier_wasteland.mdl", true)
			//self.SetModel("models/combine_soldier_wasteland.mdl")
			PrecacheModel("models/combine_soldier.mdl", true)
			self.SetModel("models/combine_soldier.mdl")
		}
		else if ( startswith(GetMapName(), "d2_prison_") || GetMapName() == "d2_coast_12" )
		{
			PrecacheModel("models/combine_soldier_prisonguard.mdl", true)
			self.SetModel("models/combine_soldier_prisonguard.mdl")
		}
		else
		{
			PrecacheModel("models/combine_soldier.mdl", true)
			self.SetModel("models/combine_soldier.mdl")
		}
	}

}

function OnPostSpawn()
{
	if ( IsOTA() && IsMedic() )
	{
		self.AddSpawnFlags(131072)
	}
	else if ( IsGrunt() )
	{
		SpawnPropaneTank()
	}
	
	if (::m_bSpeedyCombine) {
		EntFireByHandle(self, "SetSpeedModifier", "1.25", 0.00, null, null)
	}
	
	if ( RandomInt(0,1) == 0 && self.GetActiveWeapon() != null && self.GetActiveWeapon().GetClassname() == "weapon_smg1" )
	{
		//EntFireByHandle(self, "ChangeWeapon", "weapon_mp5", 0.00, null, null)
	}
	
	if ( startswith(self.GetName(), "npc_combine_stationary_") )
	{
		self.CapabilitiesRemove(bits_CAP_MOVE_GROUND)
	}
	
	if ( IsOTA() ) {
		if ( self.GetName() == "arrest_police_1" || self.GetName() == "arrest_police_2" )
		{
			EntFireByHandle(self, "ChangeWeapon", "weapon_stunstick", 0.00, null, null)
		}
		else if ( self.GetName() == "beat_cop1" )
		{
			self.AddSpawnFlags(SF_METROPOLICE_ARREST_ENEMY)
		}
	}
	
	if ( IsMetroCop() && IsOfficeCop() )
	{
		EntFireByHandle(self, "AddContext", "classname:npc_citizen", 0.00, null, null)
	}
	else if ( IsMetroCop() && IsEliteCop() )
	{
		self.SetMaxHealth(ELITE_COP_HEALTH)
		self.SetHealth(self.GetMaxHealth())
	}
	else if ( IsOTA() )
	{
		self.SetMaxHealth( Convars.GetInt("sk_combine_s_health") )
		self.SetHealth(self.GetMaxHealth())
		
		EntFireByHandle(self, "AddContext", "classname:npc_combine_s", 0.00, null, null)
		EntFireByHandle(self, "ChangeWeapon", "weapon_smg1", 0.00, null, null)
		
		if ( self.GetClassname() == "npc_combine_s" )
		{
			EntFireByHandle(self, "SetTacticalVariant", "1", 0.00, null, null)
		}
	}
	
	if ( startswith(self.GetName(),"stationary_cop_") )
	{
		self.CapabilitiesRemove(bits_CAP_MOVE_GROUND)
		NetProps.SetPropInt(self, "m_bKeepFacingPlayer", 1)
	}
	
	if ( RandomInt(0,1) == 0 && self.GetActiveWeapon() != null && self.GetActiveWeapon().GetClassname() == "weapon_smg1" )
	{
		//EntFireByHandle(self, "ChangeWeapon", "weapon_smg2", 0.00, null, null)
	}
	
	if (::m_bSpeedyCombine) {
		EntFireByHandle(self, "SetSpeedModifier", "1.25", 0.00, null, null)
	}
}

function OnDeath()
{
	if ( IsGrunt() )
	{
		EntFire(self.GetName() + "_propane", "Kill")
	}
	
	if ( IsMedic() )
	{
		local ent = null
		while((ent = Entities.FindByClassnameWithin(ent,"npc_combine_s",self.GetOrigin(),MEDIC_HEAL_RANGE)) != null)
		{
			if ( ent == self ) continue;
			local otherScope = ent.GetScriptScope();
			if (otherScope == null) continue;
			if ("HasIncreasedHealth" in otherScope)
			{
				ent.SetMaxHealth(otherScope.OriginalHealth);
				if (ent.GetHealth() > ent.GetMaxHealth()) {
					ent.SetHealth(ent.GetMaxHealth());
				}
			}
		}
		
		SpawnEntityFromTable("item_healthkit", {origin = self.GetOrigin()})
	}
	
	return ::OnKilledEnemy(self)
}

function InputStartGlowing()
{
	local glowEnt = SpawnEntityFromTable("point_glow", {target = self.GetName(), GlowColor = "0 255 0 255"})
	EntFireByHandle(glowEnt, "Enable", "", 0.1)
	EntFireByHandle(glowEnt, "Disable", "", 0.5)
	EntFireByHandle(glowEnt, "Enable", "", 1.0)
	EntFireByHandle(glowEnt, "Disable", "", 1.5)
	EntFireByHandle(glowEnt, "Kill", "", 5.0)
}

// Skin Ranges
// Skin 0 corresponds to regular soldier
// Skin 1 corresponds to shotgun soldier
// Skin 2 corresponds to medic soldier
// Skin 3 corresponds to HLA styled grunt
function IsMedic()
{
	return ( self.GetSkin() == 2 )
}

function IsGrunt()
{
	return ( self.GetSkin() == 3 )
}

function MedicCheckForAllies()
{
    local ent = null
    while((ent = Entities.FindByClassnameWithin(ent,"npc_combine_s",self.GetOrigin(),MEDIC_HEAL_RANGE)) != null)
    {
		if ( ent == self ) continue;
		local myScope = self.GetScriptScope();
		if (myScope == null) continue;
		if ("IsMedic" in myScope && !myScope.IsMedic()) continue;
		local otherScope = ent.GetScriptScope();
		if (otherScope == null) continue;
		if ("HasIncreasedHealth" in otherScope) continue;
		if (ent.GetHealth() < ent.GetMaxHealth()) {
			otherScope.OriginalHealth <- ent.GetMaxHealth();
			otherScope.HasIncreasedHealth <- true;
			
			ent.SetMaxHealth(ent.GetMaxHealth() * 2);
			ent.SetHealth(ent.GetMaxHealth());
			EntFireByHandle(ent, "StartGlowing", "", 0.00, self, self);
		}
    }
}

function Update()
{
	if (IsMedic()) {
		MedicCheckForAllies()
	}
	
	return -1
}