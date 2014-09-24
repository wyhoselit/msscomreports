
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/9/24
-- 560,565,567-572,4656
/*

Todo: cant multi Exclude

EXEC	[dbo].[FS_ACS_Domain_Access_Fail]
		@StartDate =  '2014/3/13' --dateadd(dd,-2,getdate())
		,@EndDate =  '2014/3/14' --dateadd(dd,0,getdate())
		,@EventMachine = '<ALL>'
		,@user_SID = NULL  -- N'%500'
		,@UserDomain = ''
		,@UserAccount = ''
		,@ObjectExclude = 'C:\Windows\WinSxS\x86_microsoft-windows-c..ent-xpsgdiconverter_31bf3856ad364e35_6.3.9600.16477_none_a79a0cc106df8a02\XpsGdiConverter.dll|C:\Windows\WinSxS\x86_microsoft-windows-store-licensing-client_31bf3856ad364e35_6.3.9600.16384_none_9baf933724a5b812\OEMLicense.dll' --null -- '%device%'
		,@ProgramExclude = 'C:\Windows\System32\svchost.exe|C:\Windows\System32\services.exe' --'%system%'
		,@maxrow = 100
*/		
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_ACS_Domain_Access_Fail', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_ACS_Domain_Access_Fail;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_ACS_Domain_Access_Fail')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_ACS_Domain_Access_Fail AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_ACS_Domain_Access_Fail
	@StartDate datetime,
	@EndDate datetime = NULL,
	@EventMachine nvarchar(max) = Null,
	@user_SID nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
	@ObjectExclude nvarchar(max) = NULL,
	@ProgramExclude nvarchar(max) = NULL,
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
/**
Event: 570
Application operation attempt:
Application Name: Microsoft Operations Manager
Application Instance ID: (0x00x43DD2)
Object Name: GetUserRolesForOperationAndUser
Scope Names: 2537b367-6d74-4110-b0b5-1f51c1b1b09e
Client Name: <user name>
Client Domain: <domain>
Client Context ID: (0x00x2715D)
Role: <role>
Groups: <group>
Operation Name: UserRole__Get (150)

Event: 560
Operating Systems 	Windows Server 2000
Windows XP
Windows Server 2003
Category 	Object Access
Type 	Success
Failure
Corresponding events
in Windows 2008
and Vista 	4656   

	Object Open:
    Object Server: Security
    Object Type: File
Object Name: C:\Documents and Settings\All Users\Application Data\Microsoft\Crypto\RSA\MachineKeys\786999f5617b331428135848d30802a1_95722ae1-5c2c-44ed-b461-2ffde378ef2f
    New Handle ID: -
    Operation ID: {0,1378043}
    Process ID: 848
    Primary User Name: SERVER$
    Primary Domain: @HOMENETWORK
    Primary Logon ID: (0x0,0x3E7)
Client User Name: Administrator
    Client Domain: SERVER
    Client Logon ID: (0x0,0xE816)
    Accesses READ_CONTROL
        SYNCHRONIZE
        WriteData (or AddFile)
        AppendData (or AddSubdirectory or CreatePipeInstance)
        WriteEA
        ReadAttributes
        WriteAttributes

Privileges
562,563,564 Type = Success

*/

WITH ACSData AS
		(
	SELECT  AgentMachine, 
					EventMachine , 
					CreationTime, 
					 [UserDomain] =     HeaderDomain ,
					 [UserAccount]  = HeaderUser, 
					 [UserSID] = HeaderSid, 
					 EventId ,
					 [ObjectName] = string02  ,
					 [ObjectProgram] = string01   ,
					 [ObjectAccess] = string05
	FROM             AdtServer.dvAll5 ( NOLOCK )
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
					AND EventId IN (560,565,567,568,569,571)
					AND 
					( 
						@EventMachine is null 
							or @EventMachine = ''
							or CHARINDEX('<ALL>', @EventMachine )>0
							or EventMachine like MachineFilter.Item
					)
					AND [S/F]='F' 
					--AND (Right(HeaderUser,1) <> '$') 
									AND 
				(
					@ObjectExclude='' 
					or @ObjectExclude is null
					or string02 not  in( select item from dbo.FS_ACS_DelimitedSplit8K(@ObjectExclude, '|' ) )
				)
			AND
				(
					@ProgramExclude='' 
					or @ProgramExclude is null 
					or string01  not in (select item from dbo.FS_ACS_DelimitedSplit8K(@ProgramExclude, '|' ))
				)
				
				)
	AND
	(
		(
			 CHARINDEX('<ALL>', @user_SID ) > 0
			or CHARINDEX('[N/A]', @user_SID ) >0
			or @user_SID = ''
			or @user_SID is null
			or
			headerSid like include_usersid.item
		)
		AND
		(
			CHARINDEX('<ALL>', @UserAccount ) > 0
			or @UserAccount = ''
			or @UserAccount is null
			or
			case 
				when charindex('@',  HeaderUser) > 0 then left(  HeaderUser ,charindex('@', HeaderUser)-1)
				else  HeaderUser 
			end 
				like userAccount.item 
		)
		AND
		(
				CHARINDEX('<ALL>', @UserDomain) >0
				or @UserDomain = ''
				or @UserDomain  is null
				or
				HeaderDomain   like userDomain.item 
			)
	)

	UNION
	-- 570
	SELECT  AgentMachine, 
					EventMachine , 
					CreationTime, 
					 [UserDomain] =     HeaderDomain ,
					 [UserAccount]  = HeaderUser, 
					 [UserSID] = HeaderSid, 
					 EventId ,
					 [ObjectName] = string03 ,
					 [ObjectProgram] = string01   ,
					 [ObjectAccess] = ''  
	FROM             AdtServer.dvAll5 ( NOLOCK )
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
					AND EventId IN (570)
					AND 
					( 
						@EventMachine is null 
							or @EventMachine = ''
							or CHARINDEX('<ALL>', @EventMachine )>0
							or EventMachine like MachineFilter.Item
					)
					AND [S/F]='F' 
					--AND (Right(HeaderUser,1) <> '$') 
				AND 
				(
					@ObjectExclude='' 
					or @ObjectExclude is null
					or string03 not  in (select item from dbo.FS_ACS_DelimitedSplit8K(@ObjectExclude, '|' ))  
				)
			AND
				(
					@ProgramExclude='' 
					or @ProgramExclude is null 
					or string01  not  in (select item from dbo.FS_ACS_DelimitedSplit8K(@ProgramExclude, '|' ))  
				)
				)
	AND
	(
		(
			CHARINDEX('<ALL>',  @user_SID  )>0
			or CHARINDEX('[N/A]', @user_SID )>0
			or @user_SID = ''
			or @user_SID is null
			or
			headerSid like include_usersid.item
		)
		AND
		(
			CHARINDEX('<ALL>', @UserAccount ) >0
			or @UserAccount = ''
			or @UserAccount is null
			or
			case 
				when charindex('@',  HeaderUser) > 0 then left(  HeaderUser ,charindex('@', HeaderUser)-1)
				else  HeaderUser 
			end 
				like userAccount.item 
		)
		AND
		(
				CHARINDEX('<ALL>', @UserDomain )>0
				or @UserDomain = ''
				or @UserDomain  is null
				or
				HeaderDomain   like userDomain.item 
			)
	)


				
	UNION
	--4656
	SELECT  AgentMachine, 
					EventMachine , 
					CreationTime, 
					 [UserDomain] =     PrimaryDomain ,
					 [UserAccount]  = PrimaryUser, 
					 [UserSID] = PrimarySID, 
					 EventId ,
					 [ObjectName] = string02  ,
					 [ObjectProgram] = String04 ,
					 [ObjectAccess] = string05 
	FROM             AdtServer.dvAll5 ( NOLOCK )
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
					AND EventId IN (4656)
					AND 
					( 
						@EventMachine is null 
							or @EventMachine = ''
							or CHARINDEX('<ALL>', @EventMachine )>0
							or EventMachine like MachineFilter.Item
					)
					AND [S/F]='F' 
					--AND (Right(PrimaryUser,1) <> '$') 
						AND 
					(
						@ObjectExclude='' 
						or @ObjectExclude is null
						or
						 string02  not in(  select item from  dbo.FS_ACS_DelimitedSplit8K(@ObjectExclude,'|')  )
					)
					AND 
					(
						@ProgramExclude='' 
						or @ProgramExclude is null
						or
						 string04  not in (select item from dbo.FS_ACS_DelimitedSplit8K(@ProgramExclude, '|' ))  
					)
					
				)
	AND
	(
		(
			 CHARINDEX('<ALL>', @user_SID )>0
			or CHARINDEX('[N/A]', @user_SID )>0
			or @user_SID = ''
			or @user_SID is null
			or
			PrimarySID like include_usersid.item
		)
		AND
		(
			CHARINDEX('<ALL>', @UserAccount )>0
			or @UserAccount = ''
			or @UserAccount is null
			or
			case 
				when charindex('@',   PrimaryUser   )> 0 
					then left(PrimaryUser ,charindex('@', PrimaryUser )-1)
				else  PrimaryUser  
			end 
				like userAccount.item
		)
		AND
		(
				CHARINDEX('<ALL>', @UserDomain)>0
				or @UserDomain = ''
				or @UserDomain  is null
				or
				 PrimaryDomain like userDomain.item
			)
	)

) -- WITH


select 
-- ALLRow
	AgentMachine
	=CASE
		when  R.DR <= @hostview then
	   AgentMachine
	   ELSE
		case  when  CHARINDEX('.',  AgentMachine  )>0 then LEFT(AgentMachine,CHARINDEX('.',  AgentMachine  ) -1) + '@Foreshow.trial'
				 else AgentMachine  + '@Foreshow.trial'
		end
	END
,		EventMachine  
=CASE
		when  R.DR <= @hostview then
	   EventMachine
	   ELSE
		 case  when  CHARINDEX('.',  EventMachine  )>0 then LEFT(EventMachine,CHARINDEX('.',  EventMachine  ) -1) + '@Foreshow.trial'
				 else EventMachine  + '@Foreshow.trial'
		end
	END
	
,		CreationTime
,		 [UserDomain]
,		 [UserAccount]
,		 [UserSID]
,		 EventId
,		 [ObjectName] 
,		 [ObjectProgram]
,		 [ObjectAccess] 
, EventDesc = dbo.FS_ACS_EVENTDESCRIPTION(EventId,'F') 
,[EventMachineTotal] 				
,[Total]
From
(
select 
[RowNumber] =  ROW_Number() OVER (PARTITION BY EventMachine ORDER BY CreationTime) 
,DR = DENSE_RANK()  over 	(ORDER by EventMachine ) 
,[EventMachineTotal] =  Count(EventMachine) OVER (PARTITION BY EventMachine ) 
,[Total] =  Count(EventMachine) OVER () 
, * from ACSData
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

GRANT EXECUTE ON dbo.[FS_ACS_Domain_Access_Fail] TO AdtServer
GO

