USE [OperationsManagerAC]
GO

DECLARE	@return_value int
DECLARE @StartDate datetime, @EndDate Datetime
select @StartDate = dateadd(dd,-2,getdate()),@EndDate = dateadd(dd,-1,getdate())


EXEC	 [dbo].[FS_Domain_LoginFail]
		@StartDate ,
		@EndDate,
		@AgentMachine = NULL,
		@user_SID = N'[ALL]',
		@UserDomain = NULL,
		@UserAccount = NULL,
		@maxrow = 100


GO
