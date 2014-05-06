USE [OperationsManagerAC]
GO

DECLARE	@return_value int
DECLARE @StartDate datetime, @EndDate Datetime
select @StartDate = dateadd(dd,-2,getdate()),@EndDate = dateadd(dd,0,getdate())

EXEC	 [dbo].[FS_Domain_LoginLogout]
		@StartDate,
		@EndDate,
		@AgentMachine = NULL,
		@User_SID = N'%18',
		@UserDomain = 'NT AUTHORITY',
		@UserAccount = 'a___p,c_____p,system'


GO
