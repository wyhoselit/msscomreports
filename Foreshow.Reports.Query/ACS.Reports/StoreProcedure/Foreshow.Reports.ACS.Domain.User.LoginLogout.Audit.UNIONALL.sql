USE [OperationsManagerAC]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2010/1/28
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_Domain_LoginLogout_Union', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_Domain_LoginLogout_Union;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_Domain_LoginLogout_Union')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_Domain_LoginLogout_Union AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_Domain_LoginLogout_Union
	@StartDate datetime,
	@EndDate datetime = NULL,
	@AgentMachine nvarchar(max) = Null,
	@user_SID nvarchar(max) = Null,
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

 if @user_SID is null set @user_SID = ''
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

--528,538,551

SELECT         
    AgentMachine
	, EventMachine
    , CreationTime
    , [UserDomain]=   HeaderDomain 
    , [UserAccount]=  HeaderUser											  
    , [UserSID] =   HeaderSid 
	, EventId
	,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F])
FROM             AdtServer.dvAll5  ( NOLOCK )
CROSS
APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
CROSS
APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
CROSS
APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
WHERE 
	(        
		(CreationTime BETWEEN @StartDate AND @EndDate ) 
		AND eventid in (528,538,551) 
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select item from dbo.fn_DelimitedSplit8K(@AgentMachine,',')) 
					)
		and  string01 <> '3' 
		and right(  HeaderUser,1) <>'$'
	)
	AND
	(
		(
			@user_SID <> '' and 
			(
				 @user_SID = '[ALL]'  
				or LTRIM(RTRIM(@user_SID)) = ',' 
				or headerSid 
				 like include_usersid.item 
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
						when charindex('@', HeaderUser )> 0 
							then left( HeaderUser ,charindex('@', HeaderUser)-1)
						else HeaderUser  
					end
						like userAccount.item 
				)
			)
			AND (
				@UserDomain <> '' and
				( 
					@UserDomain = '[ALL]' 
					 or HeaderDomain
					  like userDomain.item 
				)
			)
		)
	)
UNION ALL
-- 540
SELECT         
    AgentMachine
	, EventMachine
    , CreationTime
    , [UserDomain]=  ClientDomain 
    , [UserAccount]=  ClientUser 
    , [UserSID] =  ClientSID 
	, EventId
	,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F])
FROM             AdtServer.dvAll5  ( NOLOCK )
CROSS
APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
CROSS
APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
CROSS
APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
WHERE 
	(        
		(CreationTime BETWEEN @StartDate AND @EndDate ) 
		AND eventid in (540) 
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select item from dbo.fn_DelimitedSplit8K(@AgentMachine,',')) 
					)
		and string01 <> '3' 
		and right(ClientUser,1) <>'$'
	)
	AND
	(
		(
			@user_SID <> '' and 
			(
				 @user_SID = '[ALL]'  
				or LTRIM(RTRIM(@user_SID)) = ',' 
				or
				 clientSid
				 like include_usersid.item 
			)
		)
		OR 
		(
			(
				@UserAccount <> '' and 
				(
					@UserAccount = '[ALL]' 
					or
					(case 
						when charindex('@',ClientUser)> 0 
							then left(ClientUser,charindex('@',ClientUser)-1)
						else ClientUser
					end )
							like userAccount.item 
				)
			)
			AND (
				@UserDomain <> '' and
				( 
					@UserDomain = '[ALL]' 
					or
					ClientDomain
					  like userDomain.item 
				)
			)
		)
	)
UNION ALL
--4624,4634,4647
SELECT         
    AgentMachine
	, EventMachine
    , CreationTime
    , [UserDomain]=  TargetDomain
    , [UserAccount]=  TargetUser 
    , [UserSID] =  TargetSID 
	, EventId
	,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F])
FROM             AdtServer.dvAll5  ( NOLOCK )
CROSS
APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
CROSS
APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
CROSS
APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
WHERE 
	(        
		(CreationTime BETWEEN @StartDate AND @EndDate ) 
		AND eventid in (4624,4634,4647) 
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select item from dbo.fn_DelimitedSplit8K(@AgentMachine,',')) 
					)
		and string02 <> '3' 
		and right( targetUser,1) <>'$'
	)
	AND
	(
		(
			@user_SID <> '' and 
			(
				 @user_SID = '[ALL]'  
				or LTRIM(RTRIM(@user_SID)) = ',' 
				or
				 targetSID 
				 like include_usersid.item 
			)
		)
		OR 
		(
			(
				@UserAccount <> '' and 
				(
					@UserAccount = '[ALL]' 
					or

					(case 
						when charindex('@', targetUser )> 0 
							then left( targetUser ,charindex('@', targetUser )-1)
						else  targetUser 
					end )
						like userAccount.item 
				)
			)
			AND (
				@UserDomain <> '' and
				( 
					@UserDomain = '[ALL]' 
					or
					targetDomain 
					  like userDomain.item 
				)
			)
		)
	)


	ORDER BY  CreationTime


 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_Domain_LoginLogout_Union] TO AdtServer
GO

