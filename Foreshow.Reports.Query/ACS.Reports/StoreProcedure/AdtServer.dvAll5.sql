	SELECT  AgentMachine, 
					EventMachine , 
					CreationTime, 
					 [UserDomain] =     PrimaryDomain ,
					 [UserAccount]  = PrimaryUser, 
					 [UserSID] = PrimarySID, 
					 EventId ,
					EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F]) ,
					 [ObjectName] = string02  ,
					 [ObjectProgram] = ''  ,
					 [ObjectAccess] = string05 
	FROM             AdtServer.dvAll5 ( NOLOCK )
	