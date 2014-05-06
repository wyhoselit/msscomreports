USE [OperationsManagerAC]
GO

DECLARE	@return_value int

EXEC	 [dbo].[FS_Domain_LoginLogout_UNION]
		@StartDate = N'2011/1/25',
		@EndDate = N'2011/1/26',
		@AgentMachine = NULL,
		@User_SID = N'',
		@UserDomain = '[all]',
		@UserAccount = 'iusr%'


GO