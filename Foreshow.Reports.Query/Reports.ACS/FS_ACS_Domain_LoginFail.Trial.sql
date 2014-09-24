
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/4/17
-- User_SID all record as S-1-0-0
/*


EXEC	 [dbo].[FS_ACS_Domain_LoginFail]
		@StartDate =  '2012/10/2' --dateadd(dd,-2,getdate()),
		,@EndDate =  '2012/10/3' --dateadd(dd,0,getdate()),
		,@EventMachine = NULL -- 'SCOM%' -- NULL
		,@user_SID = NULL --N'S-_-0-0' -- N'%18' --'[N/A]' --N'<ALL>'
		,@UserDomain = NULL --'FORE%,slow%' --NULL --NULL
		,@UserAccount = ''  --'slowhand%' -- NULL --'Admin%'-- 'Admin%,slow%' --NULL
	    ,@LoginType  = '2,8,10,3' --NULL
		,@maxrow = 100
*/
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_ACS_Domain_LoginFail', 'P' ) IS NOT NULL
--    DROP PROCEDURE dbo.FS_ACS_Domain_LoginFail;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_ACS_Domain_LoginFail')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_ACS_Domain_LoginFail AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_ACS_Domain_LoginFail
	@StartDate datetime,
	@EndDate datetime = NULL,
	@EventMachine nvarchar(max) = Null,
	@user_SID nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
	@LoginType nvarchar(max) = NULL,
	@maxrow int = NULL
WITH ENCRYPTION
AS
BEGIN
set nocount on
  DECLARE @Error int
  DECLARE @ExecError int

  
  DECLARE @maxview int
  DECLARE @hostview int
  
  select @maxview = 12 , @hostview =10
  
  
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

--remove hour min sec....
if @EndDate is null
	set @EndDate = GETDATE()

 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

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

WITH ACSData AS
		(
	SELECT
		id
		, AgentMachine
		, EventMachine
		, CreationTime
		, [UserDomain] =    case when len(EventId)=3 Then  PrimaryDomain  Else   TargetDomain End
		, [UserAccount] = case when len(EventId)=3 Then PrimaryUser Else TargetUser End
		, [UserSID] = case when len(EventId)=3 Then PrimarySid Else TargetSid End
		,EventId
		,PrimaryUser
		,ClientUser
		,[LogonType] = String01
		FROM             AdtServer.dvAll5  (NOLOCK)
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@user_SID,',') include_usersid
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@UserAccount,',') userAccount
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@UserDomain,',') userDomain
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@EventMachine,',') MachineFilter
	WHERE
	(
		(CreationTime BETWEEN @StartDate AND @EndDate)
		AND 
		( 
			@EventMachine is null 
				or @EventMachine = ''
				or CHARINDEX('<ALL>', @EventMachine ) > 0
				or EventMachine like MachineFilter.Item
		)
		AND 
			(
				EventId IN (529,530,531,532,533,534,535,537,539)
				OR (EventId = 4625 and string03 = '0xc000006d' )
			)
		AND ( @LoginType is null  
				or @LoginType = ''
				or CHARINDEX('<ALL>',  @LoginType )> 0
				or @LoginType = '-1'
				or String01 in (select Int_Value from dbo.FS_ACS_ParseText2Table(@LoginType,',') ) 
				)
		--AND  right( (case when len(eventid)=3 then PrimaryUser else targetUser end )  ,1) <> '$'
	) -- Event
	AND
	(
		
		(
			CHARINDEX('<ALL>',  @UserAccount ) > 0
			or @UserAccount = ''
			or @UserAccount is null
			or
			case
				when charindex('@', ( case when len(eventid) =3 then PrimaryUser else TargetUser end)  )> 0
				 then left( (case when len(eventid) =3 then PrimaryUser else TargetUser end) ,charindex('@',( case when len(eventid) =3 then PrimaryUser else TargetUser end))-1)
				else ( case when len(eventid) =3 then PrimaryUser else TargetUser end)
			end
				like userAccount.item
		)
		AND
		(
				CHARINDEX('<ALL>',  @UserDomain ) > 0
				or @UserDomain = ''
				or @UserDomain  is null
				or
				 case when len(eventid) =3 then PrimaryDomain else TargetDomain end    
				 like userDomain.item
			)
	)
) --WITH

select

	id
	,AgentMachine
	=CASE
		when  R.DR <= @hostview then
	   AgentMachine
	   ELSE
		 case  when  CHARINDEX('.',  AgentMachine  )>0 then LEFT(AgentMachine,CHARINDEX('.',  AgentMachine  ) -1) + '@Foreshow.trial'
				 else AgentMachine  + '@Foreshow.trial'
		end
	END
	,EventMachine  
	=CASE
		when  R.DR <= @hostview then
	   EventMachine
	   ELSE
		case  when  CHARINDEX('.',  EventMachine  )>0 then LEFT(EventMachine,CHARINDEX('.',  EventMachine  ) -1) + '@Foreshow.trial'
				 else EventMachine  + '@Foreshow.trial'
		end
	END
	, CreationTime
	, [UserSID]
	, [UserDomain] 
	, [UserAccount] 
	,EventId
	,PrimaryUser
	,ClientUser
	,[LogonType]
	, LoginTypeDesc =
	(CASE   [LogonType]
		WHEN  2 Then 'Interactive'
		WHEN 3 Then 'Network'
		WHEN 4 Then 'Batch'
		WHEN 5 Then 'Service'
		WHEN  7 Then 'Unlock'
		WHEN 8 Then 'NetworkCleartext'
		WHEN  9 Then 'NewCredentials'
		WHEN  10 Then 'RemoteInteractive'
		WHEN  11 Then 'CachedInteractive' 
		Else 'Unknown' 
	 END )
	,EventDesc = dbo.FS_ACS_EVENTDESCRIPTION(EventId,'F')
	,[EventMachineTotal] 
	,[Total]

	  From
(
select
	[RowNumber] =  ROW_Number() OVER (PARTITION BY EventMachine ORDER BY CreationTime)
	,DR = DENSE_RANK()  over 	(ORDER by EventMachine ) 
	,[EventMachineTotal] =  Count(EventMachine) OVER (PARTITION BY EventMachine )
	,[Total] =  Count(EventMachine) OVER ()
	,*
	 from ACSData
) R where
(
RowNumber  <= @maxrow
OR @maxrow is null
)
and R.DR <= @maxview


 SET @Error = @@ERROR

QuitError:
  RETURN @Error

END
GO

GRANT EXECUTE ON dbo.[FS_ACS_Domain_LoginFail] TO AdtServer
GO

