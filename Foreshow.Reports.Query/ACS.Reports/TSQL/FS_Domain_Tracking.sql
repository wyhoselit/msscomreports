USE [OperationsManagerAC]
GO

DECLARE	@return_value int
DECLARE @StartDate datetime, @EndDate Datetime

select @StartDate = dateadd(dd,-2,getdate()),@EndDate = dateadd(dd,-1,getdate())
EXEC	 [dbo].[FS_Domain_Tracking]
		@StartDate ,
		@EndDate,
		@AgentMachine = NULL,
		@user_SID = '%500',
		@UserDomain = NULL,
		@UserAccount = NULL,
		@target_SID = N'',
		@targetDomain = '[ALL]',
		@targetUser = N'[ALL]',
		@maxrow = NULL


GO
