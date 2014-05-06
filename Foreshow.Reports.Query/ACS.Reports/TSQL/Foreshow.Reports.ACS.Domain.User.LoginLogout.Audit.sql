
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2010/1/15
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_Domain_LoginLogout', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_Domain_LoginLogout;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_Domain_LoginLogout')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_Domain_LoginLogout AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_Domain_LoginLogout
	@StartDate datetime,
	@EndDate datetime = NULL,
	@AgentMachine nvarchar(max) = Null,
	@include_sid nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL
WITH ENCRYPTION 
AS
BEGIN
set nocount on
  DECLARE @Error int
  DECLARE @ExecError int
  
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  
--remove hour min sec....
if @EndDate is null 
	set @EndDate = GETDATE()
	
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

 if @include_sid is null set @include_sid = ''
 if @UserAccount is null set @UserAccount = ''
 if @UserDomain is null set @UserDomain = ''

 -- comment: sp_password 
 
Declare @TimeZoneOffset int
SELECT @TimeZoneOffset = DATEDIFF(MINUTE,GetDate(),GetUTCDate());

Declare @localZoneOffset int
SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());

--Convert to UTC Time
-- set @StartDate = Dateadd(minute,@TimeZoneOffset ,@StartDate)
-- set @EndDate = Dateadd(minute,@TimeZoneOffset,@EndDate)

--Print @StartDate
--Print @EndDate

SELECT         
    AgentMachine
	, EventMachine
    , CreationTime
    , [UserDomain]=  case when len(EventId)=3 then HeaderDomain else TargetDomain End
    , [UserAccount]=  case when len(EventId)=3 then  HeaderUser else TargetUser End
    , EventId
	,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F])
FROM             AdtServer.dvAll5
CROSS
APPLY dbo.fn_DelimitedSplit8K(@include_sid,',') include_sid
CROSS
APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
CROSS
APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
WHERE         
	(CreationTime BETWEEN @StartDate AND @EndDate ) 
	AND eventid in (528,538,540,551,4624,4634,4647) 
	AND ( @AgentMachine is null or 
				@AgentMachine = '[ALL]' 
				or AgentMachine in (select item from dbo.fn_DelimitedSplit8K(@AgentMachine,',')) 
				)
	and string01 <> '3' 
	and right(targetUser,1) <> '$' 
	and right(HeaderUser,1) <>'$'
	AND
	(
		(
			@include_sid = '' 
			or LTRIM(RTRIM(@include_sid)) = ',' 
			or
			TargetSid   like include_sid.item 
		)
		OR 
		(
			(
				@UserAccount = '' 
				or LTRIM(RTRIM(@UserAccount)) = ',' 
				or
				case 
					when charindex('@',TargetUser)> 0 then left(TargetUser,charindex('@',TargetUser)-1)
					else TargetUser end 
					like userAccount.item 
			)
			AND (
				@UserDomain = '' 
				or LTRIM(RTRIM(@UserDomain)) = ',' 
				or
				TargetDomain   like userDomain.item 
			)
		)
	)

	ORDER BY  CreationTime

 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_Domain_LoginLogout] TO AdtServer
GO

