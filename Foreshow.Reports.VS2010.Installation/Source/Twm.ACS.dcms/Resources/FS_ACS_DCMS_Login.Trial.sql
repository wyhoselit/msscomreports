SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2017/7/5
/*
select top 100 * from AdtServer.dvAll5 with ( NOLOCK ) where eventid in (528, 540 ,4624)

declare @from datetime
set @from  = dateadd(dd,-7,getdate()) 
EXEC	 [dbo].[FS_ACS_DCMS_Login]
		@StartDate =  @from --'2012/10/5' --dateadd(dd,-2,getdate())
		,@EndDate =  '2012/10/6' --dateadd(dd,0,getdate())
		,@EventMachine = NULL
		,@User_SID =   NULL -- '' --  '[N/A]' --'%18'--'<ALL>' -- N'%18' '%500'
		,@UserDomain =  NULL -- 'NT%' -- NULL --'NT AUTHORITY'
		,@UserAccount =  '%[^$]'
		--,@UserAccount =   'Admin%,system' 
		--,@UserAccount =  NULL
		--,@UserAccount =   'ANO%' -- 'a___p,c_____p,system'
	    --,@UserAccountExclude = NULL
		,@UserAccountExclude = 'administrator,ANONYMOUS LOGON'
		,@LoginType  = NULL
		,@maxrow = 100
		
*/

-- =============================================
--IF OBJECT_ID ( 'dbo.FS_ACS_DCMS_Login', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_ACS_DCMS_Login;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_ACS_DCMS_Login')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_ACS_DCMS_Login AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_ACS_DCMS_Login
	@StartDate datetime,
	@EndDate datetime = NULL,
	@EventMachine nvarchar(max) = Null,
	@user_SID nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
	@UserAccountExclude nvarchar(max) = NULL,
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

--528, 540 ,4624
/*
select * from AdtServer.dvHeader where 
	EventId in (528, 540 ,4624) 
	and (CreationTime BETWEEN @StartDate AND @EndDate ) 
*/
;WITH ACSData AS
		(
		
--Print @StartDate
--Print @EndDate
--528

SELECT         
    AgentMachine
	, EventMachine
    , CreationTime
    , [UserDomain]=   PrimaryDomain 
    , [UserAccount]=  PrimaryUser											  
    , [UserSID] =   PrimarySid 
	, EventId
	, [S/F]
	, [LogonType] = String01
	, [NetworkAddress] =String02
	, WorkStation = String05
	, [Port] = String03
--	, [LoginProcess] = String08
--	,[AuthenticationPackage] = String09
	FROM             AdtServer.dvAll5 with ( NOLOCK )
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
	(CreationTime BETWEEN @StartDate AND @EndDate ) 
	AND eventid = 528 
		AND 
		( 
			@EventMachine is null 
				or @EventMachine = ''
				or CHARINDEX('<ALL>', @EventMachine )>0
				or EventMachine like MachineFilter.Item
		)
	AND ( @LoginType is null or 
				@LoginType = '' or
				CHARINDEX('<ALL>', @LoginType )>0
				or @LoginType = '-1'
				or String01 in (select txt_value from dbo.FS_ACS_DCMS_ParseText2Table(@LoginType,',') ) 
				)
	AND
	 (
		@UserAccountExclude = ''
		or @UserAccountExclude is null
		or 
		case
				when charindex('@', ( case when len(eventid) =3 then PrimaryUser else TargetUser end)  )> 0
				 then left( (case when len(eventid) =3 then PrimaryUser else TargetUser end) ,charindex('@',( case when len(eventid) =3 then PrimaryUser else TargetUser end))-1)
				else ( case when len(eventid) =3 then PrimaryUser else TargetUser end)
			end
			 NOT in  (select txt_value from dbo.FS_ACS_DCMS_ParseText2Table(@UserAccountExclude,',') ) 
	 )
) -- Event

	AND
	(
		(
			 CHARINDEX('<ALL>', @user_SID  )>0
			or CHARINDEX('<N/A>', @user_SID ) > 0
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
				like userAccount.item
		)
		AND
		(
				CHARINDEX('<ALL>', @UserDomain )>0
				or @UserDomain = ''
				or @UserDomain  is null
				or
				 case when len(eventid) =3 then PrimaryDomain else TargetDomain end    
				 like userDomain.item
			)
	)

UNION
-- 540
SELECT         
    AgentMachine
	, EventMachine
    , CreationTime
    , [UserDomain]=  ClientDomain 
    , [UserAccount]=  ClientUser 
    , [UserSID] =  ClientSID 
	, EventId
	, [S/F]
	, [LogonType] = String01
	, [NetworkAddress] =String02
	, WorkStation = String05
	, [Port] = String03
--	, [LoginProcess] = String08
--	,[AuthenticationPackage] = String09
	 
	FROM             AdtServer.dvAll5  with ( NOLOCK )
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
	(CreationTime BETWEEN @StartDate AND @EndDate ) 
	AND eventid = 540 
		AND 
		( 
			@EventMachine is null 
				or @EventMachine = ''
				or CHARINDEX('<ALL>', @EventMachine )>0
				or EventMachine like MachineFilter.Item
		)
	AND ( @LoginType is null or 
				@LoginType = '' or
				@LoginType = '-1' or
				CHARINDEX('<ALL>', @LoginType) > 0 
				or String01 in (select txt_value from dbo.FS_ACS_DCMS_ParseText2Table(@LoginType,',') ) 
				)
	AND
	 (
		@UserAccountExclude = ''
		or @UserAccountExclude is null
		or 
		case
				when charindex('@', ( case when len(eventid) =3 then ClientUser else TargetUser end)  )> 0
				 then left( (case when len(eventid) =3 then ClientUser else TargetUser end) ,charindex('@',( case when len(eventid) =3 then ClientUser else TargetUser end))-1)
				else ( case when len(eventid) =3 then ClientUser else TargetUser end)
			end
		NOT  in  (select txt_value from dbo.FS_ACS_DCMS_ParseText2Table(@UserAccountExclude,',') ) 
	 )
) -- Event
	AND
	(
		(
			CHARINDEX('<ALL>',  @user_SID  )>0
			or CHARINDEX('<N/A>',@user_SID)>0
			or @user_SID = ''
			or @user_SID is null
			or
			case when len(eventid) =3 then ClientUser  else TargetSID end like include_usersid.item
		)
		AND
		(
			CHARINDEX('<ALL>', @UserAccount )>0
			or @UserAccount = ''
			or @UserAccount is null
			or
			case
				when charindex('@', ( case when len(eventid) =3 then ClientUser else TargetUser end)  )> 0
				 then left( (case when len(eventid) =3 then ClientUser else TargetUser end) ,charindex('@',( case when len(eventid) =3 then ClientUser else TargetUser end))-1)
				else ( case when len(eventid) =3 then ClientUser else TargetUser end)
			end
				like userAccount.item
		)
		AND
		(
				CHARINDEX('<ALL>', @UserDomain)>0
				or @UserDomain = ''
				or @UserDomain  is null
				or
				 case when len(eventid) =3 then ClientDomain else TargetDomain end    
				 like userDomain.item
			)
	)

UNION 
--4624
SELECT         
    AgentMachine
	, EventMachine
    , CreationTime
    , [UserDomain]=  TargetDomain
    , [UserAccount]=  TargetUser 
    , [UserSID] =  TargetSID 
	, EventId
	, [S/F]
	, [LogonType] = String02
	, [NetworkAddress] =String03
	, WorkStation = String05
	, [Port] = String04
--	, [LoginProcess] = String12
--	,[AuthenticationPackage] = String13
	FROM             AdtServer.dvAll5 with  ( NOLOCK )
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
	(CreationTime BETWEEN @StartDate AND @EndDate ) 
	AND eventid = 4624 
	AND 
		( 
			@EventMachine is null 
				or @EventMachine = ''
				or CHARINDEX('<ALL>', @EventMachine )>0
				or EventMachine like MachineFilter.Item
		)
	AND ( @LoginType is null or 
				@LoginType = '' or
				CHARINDEX('<ALL>',@LoginType )>0
				or @LoginType = '-1'
				or String02 in (select txt_value from dbo.FS_ACS_DCMS_ParseText2Table(@LoginType,',') ) 
				)
	AND
	 
	 (
		@UserAccountExclude = ''
		or @UserAccountExclude is null
		or 
		case
				when charindex('@', ( case when len(eventid) =3 then PrimaryUser else TargetUser end)  )> 0
				 then left( (case when len(eventid) =3 then PrimaryUser else TargetUser end) ,charindex('@',( case when len(eventid) =3 then PrimaryUser else TargetUser end))-1)
				else ( case when len(eventid) =3 then PrimaryUser else TargetUser end)
			end
			NOT	in  (select txt_value from dbo.FS_ACS_DCMS_ParseText2Table(@UserAccountExclude,',') ) 
	 )
) -- Event
	AND
	(
		(
			CHARINDEX('<ALL>', @user_SID )>0
			or CHARINDEX('<N/A>',@user_SID )>0
			or @user_SID = ''
			or @user_SID is null
			or
			case when len(eventid) =3 then PrimarySid  else TargetSID end like include_usersid.item
		)
		AND
		(
			CHARINDEX('<ALL>', @UserAccount)>0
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
				CHARINDEX('<ALL>', @UserDomain)>0
				or @UserDomain = ''
				or @UserDomain  is null
				or
				 case when len(eventid) =3 then PrimaryDomain else TargetDomain end    
				 like userDomain.item
			)
	)

) --WITH

select 
	[EventMachineTotal] 
	,[Total] 
	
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
    , [UserDomain]
    , [UserAccount]
    , [UserSID] 
	, EventId
	, [S/F]
	, [LogonType] 
	, [NetworkAddress] 
	, WorkStation 
	, [Port] 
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
 , Admin = dbo.FS_ACS_Dcms_Admin(EventMachine, default, default)  
	 	  From
(
	select 
	[RowNumber] =  ROW_Number() OVER (PARTITION BY EventMachine ORDER BY CreationTime) 
	,DR = DENSE_RANK()  over 	(ORDER by EventMachine ) 
	,[EventMachineTotal] =  Count(EventMachine) OVER (PARTITION BY EventMachine ) 
	,[Total] =  Count(EventMachine) OVER () 
	, *
	 
	 from ACSData
	) R where 
	(
	RowNumber  <= @maxrow
	OR @maxrow is null
	)
	
	and R.DR <= @maxview
order by EventMachineTotal Desc,EventMachine, CreationTime

 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_ACS_DCMS_Login] TO AdtServer
GO

