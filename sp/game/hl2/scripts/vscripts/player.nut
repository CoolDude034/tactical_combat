function PlayerRunCommand()
{
	if (self.IsNoclipping() == false && ::m_bSlowWalker)
	{
		command.SetForwardMove(command.GetForwardMove() * 0.1)
		command.SetSideMove(command.GetSideMove() * 0.1)
		command.SetUpMove(command.GetUpMove() * 0.1)
	}
}

Globals.SetState( Globals.GetIndex("antlion_allied"), 0 )
Globals.SetState( Globals.GetIndex("gordon_precriminal"), 0 )
Globals.SetState( Globals.GetIndex("gordon_invulnerable"), 0 )