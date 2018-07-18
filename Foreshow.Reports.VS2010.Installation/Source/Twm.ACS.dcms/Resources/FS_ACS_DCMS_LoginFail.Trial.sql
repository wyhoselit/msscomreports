
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2018/7/5
/*
declare @from datetime
set @from  = dateadd(dd,-7,getdate()) 
EXEC	 [dbo].[FS_ACS_DCMS_LoginFail]
		@StartDate = @from    -- '2012/10/5' --
		,@EndDate =  '2012/10/6' --dateadd(dd,0,getdate()),
		,@EventMachine = NULL -- 'SCOM%' -- NULL
		,@EventMachineExclude = NULL
		,@user_SID = NULL --N'S-_-0-0' -- N'%18' --'[N/A]' --N'<ALL>'
		,@UserDomain = 'slowhand' -- 'Foreshow%'-- 'FORE%,slow%' --NULL --NULL
		,@UserAccount = 'slow%'-- 'Admin%' 'Admin%,slow%' 'slow%,Admin%,<ALL>'  --NULL
	    ,@LoginType  = '2,8,10,3' --NULL
		,@maxrow = 100
*/
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_ACS_DCMS_LoginFail')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_ACS_DCMS_LoginFail AS RETURN 1')
	END 
GO

ALTER
 PROCEDURE dbo.FS_ACS_DCMS_LoginFail
	@StartDate datetime,
	@EndDate datetime = NULL,
	@EventMachine nvarchar(max) = Null,
	@EventMachineExclude nvarchar(max) = Null,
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
--529,530,531,532,533,534,535,537,539,4625
WITH ACSData AS
		(
	SELECT
		id
		, AgentMachine
		, EventMachine
		, CreationTime
		, DomainUser = case when len(EventId)=3 Then  PrimaryDomain  Else   TargetDomain End +'\' + case when len(EventId)=3 Then PrimaryUser Else TargetUser End
		, [UserDomain] =    case when len(EventId)=3 Then  PrimaryDomain  Else   TargetDomain End
		, [UserAccount] = case when len(EventId)=3 Then PrimaryUser Else TargetUser End
		, [UserSID] = case when len(EventId)=3 Then PrimarySid Else TargetSid End
		,EventId
		,NetworkAddress = [String04] + '(' + [String02]+ ')'
		,PrimaryUser
		,ClientUser
		,[LogonType] = String01
		FROM             AdtServer.dvAll5  (NOLOCK)
		CROSS
		APPLY dbo.FS_ACS_DCMS_DelimitedSplit8K(@user_SID,',') include_usersid
		CROSS
		APPLY dbo.FS_ACS_DCMS_DelimitedSplit8K(@UserAccount,',') userAccount
		CROSS
		APPLY dbo.FS_ACS_DCMS_DelimitedSplit8K(@UserDomain,',') userDomain
		CROSS
		APPLY dbo.FS_ACS_DCMS_DelimitedSplit8K(@EventMachine,',') MachineFilter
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
			@EventMachineExclude = ''
		or @EventMachineExclude is null
		or 
			EventMachine NOT IN  (select txt_value from dbo.FS_ACS_DCMS_ParseText2Table(@EventMachineExclude,',') )  
		)
		AND 
			(
				EventId IN (529,530,531,532,533,534,535,537,539)
				OR (EventId = 4625 and string03 = '0xc000006d' )
			)
		AND ( @LoginType is null or 
				@LoginType = '' or
				@LoginType = '<ALL>' 
				or @LoginType = '-1'
				or String01 in (select Int_Value from dbo.FS_ACS_DCMS_ParseText2Table(@LoginType,',') ) 
				)
	) -- Event
	AND
	(
		(
			 CHARINDEX('<ALL>', @user_SID ) > 0 
			or CHARINDEX('[N/A]', @user_SID ) > 0
			or @user_SID = ''
			or @user_SID is null
			or
			case when len(eventid) =3 then PrimarySid  else TargetSID end like include_usersid.item
		)
		AND
		(
			CHARINDEX('<ALL>', @UserAccount )>0
			or @UserAccount = ''
			or @UserAccount is null
			or
			case
				when charindex('@', ( case when len(eventid) =3 then PrimaryUser else TargetUser end)  )> 0
				 then left( (case when len(eventid) =3 then PrimaryUser else TargetUser end) ,charindex('@',( case when len(eventid) =3 then PrimaryUser else TargetUser end))-1)
				else ( case when len(eventid) =3 then PrimaryUser else TargetUser end)
			end
			like userAccount.Item
		)
		AND
		(
				CHARINDEX('<ALL>', @UserDomain) > 0
				or @UserDomain = ''
				or @UserDomain  is null
				or
				 case when len(eventid) =3 then PrimaryDomain else TargetDomain end    
				 like userDomain.item
			)
	)

) --WITH

select
 EventUserTotal
,EMTotal
,Total
,Id
,AgentMachine
,EventMachine  
	=CASE
		when  R.DR <= @hostview then
	   EventMachine
	   ELSE
		case  when  CHARINDEX('.',  EventMachine  )>0 then LEFT(EventMachine,CHARINDEX('.',  EventMachine  ) -1) + '@Foreshow.trial'
				 else EventMachine  + '@Foreshow.trial'
		end

	END
,CreationTime
,DomainUser=CASE
		when  R.DR <= @hostview then
	   DomainUser
	   ELSE
		case  when  CHARINDEX('.',  DomainUser  )>0 then LEFT(DomainUser,CHARINDEX('.',  DomainUser  ) -1) + '@Foreshow.trial'
				 else DomainUser  + '@Foreshow.trial'
		end
	END
	
,UserDomain=CASE
		when  R.DR <= @hostview then
	   UserDomain
	   ELSE
		case  when  CHARINDEX('.',  UserDomain  )>0 then LEFT(UserDomain,CHARINDEX('.',  UserDomain  ) -1) + '@Foreshow.trial'
				 else UserDomain  + '@Foreshow.trial'
		end
	END
,UserAccount=CASE
		when  R.DR <= @hostview then
	   UserAccount
	   ELSE
		case  when  CHARINDEX('.',  UserAccount  )>0 then LEFT(UserAccount,CHARINDEX('.',  UserAccount  ) -1) + '@Foreshow.trial'
				 else UserAccount  + '@Foreshow.trial'
		end
	END
, [UserSID] 
,EventId
,NetworkAddress
,PrimaryUser
,ClientUser
,LogonType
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
 ,EventDesc = dbo.FS_ACS_DCMS_EVENTDESCRIPTION(EventId,'F')
 , Admin = dbo.FS_ACS_Dcms_Admin(EventMachine, default, default)  
From
(
	select
	[RowNumber] =  ROW_Number() OVER (PARTITION BY DomainUser ORDER BY NetworkAddress, CreationTime)
	,DR = DENSE_RANK()  over 	(ORDER by DomainUser ) 
	,[EventUserTotal] =  Count(DomainUser) OVER (PARTITION BY DomainUser )
	,[EMTotal] =  Count(DomainUser) OVER (PARTITION BY EventMachine,NetWorkAddress, DomainUser )
	,[Total] =  Count(EventMachine) OVER ()
	, *

	 from ACSData
	) R where
(
RowNumber  <= @maxrow
OR @maxrow is null
)
and R.DR <= @maxview
order by EventUserTotal DESC , DomainUser,NetworkAddress, RowNumber

 SET @Error = @@ERROR

QuitError:
  RETURN @Error

END
GO

GRANT EXECUTE ON dbo.[FS_ACS_DCMS_LoginFail] TO AdtServer
GO

