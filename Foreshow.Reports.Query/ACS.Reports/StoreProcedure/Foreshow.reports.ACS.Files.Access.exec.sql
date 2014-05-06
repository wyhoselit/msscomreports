USE [OperationsManagerAC]
GO

DECLARE	@return_value int
DECLARE @StartDate datetime, @EndDate Datetime

select @StartDate = dateadd(dd,-1,getdate()),@EndDate = dateadd(dd,0,getdate())

DECLARE @AgentMachine nvarchar(100), @User_SID nvarchar(100), @UserDomain nvarchar(100), @userAccount nvarchar(100),@string02 nvarchar(100), @string05 nvarchar(100), @Default_NumList int

exec FS_FILES_ACCESS @StartDate, @EndDate,@AgentMachine ,@User_SID,@UserDomain,@UserAccount,@string02,@string05,@Default_NumList

GO

