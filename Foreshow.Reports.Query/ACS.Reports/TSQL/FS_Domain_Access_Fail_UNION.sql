USE [OperationsManagerAC]
GO

DECLARE	@return_value int

EXEC	@return_value = [dbo].[FS_Domain_Access_Fail_UNION]
		@StartDate = N'2011/1/25 00:00:00',
		@EndDate = N'2011/1/26 02:00:00',
		@AgentMachine = '[ALL]',
		@user_SID = N'',
		@UserDomain = '[ALL]',
		@UserAccount = '[ALL]',
		@string02Exclude = '',
		@string04Exclude = ''

SELECT	'Return Value' = @return_value

GO
