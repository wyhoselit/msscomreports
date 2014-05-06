USE [OperationsManagerAC]
GO

DECLARE	@return_value int
DECLARE @StartDate datetime, @EndDate Datetime

select @StartDate = dateadd(dd,-2,getdate()),@EndDate = dateadd(dd,-1,getdate())
EXEC	[dbo].[FS_Domain_Access_Fail]
		@StartDate ,
		@EndDate,
		@AgentMachine = '[ALL]',
		@user_SID = N'%500',
		@UserDomain = '[ALL]',
		@UserAccount = '',
		@string02Exclude = '',
		@string04Exclude = '',
		@maxrow = 100


GO
