
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2010/5/19
-- 560,565,567-572,4656
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_Domain_Access_Fail', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_Domain_Access_Fail;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_Domain_Access_Fail')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_Domain_Access_Fail AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_Domain_Access_Fail
	@StartDate datetime,
	@EndDate datetime = NULL,
	@AgentMachine nvarchar(max) = Null,
	@user_SID nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
	@string02Exclude nvarchar(max) = NULL,
	@string04Exclude nvarchar(max) = NULL,
	@maxrow int = NULL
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

   if @user_SID is null set @user_SID = ''
 if @UserAccount is null set @UserAccount = ''
 if @UserDomain is null set @UserDomain = ''
 if @string02Exclude is null set @string02Exclude = ''
 if @string04Exclude is null set @string04Exclude=''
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
					EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F]) ,
					 [ObjectName] = string02  ,
					 [ObjectProgram] = string01   ,
					 [ObjectAccess] = string05
	FROM             AdtServer.dvAll5 ( NOLOCK )
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@string02Exclude,'|')  string02Exclude
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@string04Exclude,'|') string04Exclude
	WHERE
				(        
					(CreationTime BETWEEN @StartDate AND @EndDate) 
					AND EventId IN (560,565,567,568,569,571)
					AND ( @AgentMachine is null or 
						@AgentMachine = '[ALL]' 
						or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
						)
					AND [S/F]='F' 
					--AND (Right(HeaderUser,1) <> '$') 
				)
				AND
				(
					(
						@user_SID <> '' and (
						@user_SID = '[ALL]'  
						or LTRIM(RTRIM(@user_SID)) = ',' 
						or
						 headerSid  like include_usersid.item 
						)
					)
					OR 
					(
						 
						(
							 @UserAccount <> '' and
							( 
								@UserAccount = '[ALL]' 
								or
								case 
									when charindex('@',  HeaderUser) > 0 then left(  HeaderUser ,charindex('@', HeaderUser)-1)
									else  HeaderUser 
								end 
									like userAccount.item 
								)
						)
						AND (
							@UserDomain <> '' and
							(
							@UserDomain = '[ALL]' 
							or
							 HeaderDomain   like userDomain.item 
							)
						)
					)
				)
				AND 
				(
					@string02Exclude='' or LTRIM(RTRIM(@string02Exclude)) = ',' or 
					string02 not  like  string02Exclude.item
				)
			AND
				(
					@string04Exclude='' or LTRIM(RTRIM(@string04Exclude)) = ',' or 
					 string04  not like string04Exclude.item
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
					EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F]) ,
					 [ObjectName] = string03 ,
					 [ObjectProgram] = string01   ,
					 [ObjectAccess] = ''  
	FROM             AdtServer.dvAll5 ( NOLOCK )
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@string02Exclude,'|')  string02Exclude
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@string04Exclude,'|') string04Exclude
	WHERE
				(        
					(CreationTime BETWEEN @StartDate AND @EndDate) 
					AND EventId IN (570)
					AND ( @AgentMachine is null or 
						@AgentMachine = '[ALL]' 
						or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
						)
					AND [S/F]='F' 
					--AND (Right(HeaderUser,1) <> '$') 
				)
				AND
				(
					(
						@user_SID <> '' and (
						@user_SID = '[ALL]'  
						or LTRIM(RTRIM(@user_SID)) = ',' 
						or
						 headerSid   like include_usersid.item 
						)
					)
					OR 
					(
						 
						(
							 @UserAccount <> '' and
							( 
								@UserAccount = '[ALL]' 
								or
								case 
									when charindex('@',   HeaderUser  )> 0 then left( HeaderUser ,charindex('@', HeaderUser )-1)
									else HeaderUser
								end 
									like userAccount.item 
								)
						)
						AND (
							@UserDomain <> '' and
							(
							@UserDomain = '[ALL]' 
							or
							 HeaderDomain   like userDomain.item 
							)
						)
					)
				)
				AND 
				(
					@string02Exclude='' or LTRIM(RTRIM(@string02Exclude)) = ',' or 
					 string03  not  like  string02Exclude.item
				)
			AND
				(
					@string04Exclude='' or LTRIM(RTRIM(@string04Exclude)) = ',' or 
					 string01 not like string04Exclude.item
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
					EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F]) ,
					 [ObjectName] = string02  ,
					 [ObjectProgram] = ''  ,
					 [ObjectAccess] = string05 
	FROM             AdtServer.dvAll5 ( NOLOCK )
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@string02Exclude,'|')  string02Exclude
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@string04Exclude,'|') string04Exclude
	WHERE
				(        
					(CreationTime BETWEEN @StartDate AND @EndDate) 
					AND EventId IN (4656)
					AND ( @AgentMachine is null or 
						@AgentMachine = '[ALL]' 
						or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
						)
					AND [S/F]='F' 
					--AND (Right(PrimaryUser,1) <> '$') 
				)
				AND
				(
					(
						@user_SID <> '' and (
						@user_SID = '[ALL]'  
						or LTRIM(RTRIM(@user_SID)) = ',' 
						or
						PrimarySID like include_usersid.item 
						)
					)
					OR 
					(
						 
						(
							 @UserAccount <> '' and
							( 
								@UserAccount = '[ALL]' 
								or
								case 
									when charindex('@',   PrimaryUser   )> 0 
										then left(PrimaryUser ,charindex('@', PrimaryUser )-1)
									else  PrimaryUser  
								end 
									like userAccount.item 
								)
						)
						AND (
							@UserDomain <> '' and
							(
							@UserDomain = '[ALL]' 
							or
							 PrimaryDomain    like userDomain.item 
							)
						)
					)
				)
				AND 
				(
					@string02Exclude='' or LTRIM(RTRIM(@string02Exclude)) = ',' or 
					 string02 not  like  string02Exclude.item
				)
			AND
				(
					@string04Exclude='' or LTRIM(RTRIM(@string04Exclude)) = ',' or 
					 string04 not like string04Exclude.item
				)
) -- WITH


select 
-- ALLRow
*  From
(
select 
[RowNumber] =  ROW_Number() OVER (PARTITION BY EventMachine ORDER BY CreationTime) 
,[EventMachineTotal] =  Count(EventMachine) OVER (PARTITION BY EventMachine ) 
,[Total] =  Count(EventMachine) OVER () 
, * from ACSData
) R where 
(
RowNumber  <= @maxrow
OR @maxrow is null
)


 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_Domain_Access_Fail] TO AdtServer
GO

