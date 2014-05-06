
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2010/1/15
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_Domain_LoginLogout_UseCase', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_Domain_LoginLogout_UseCase;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_Domain_LoginLogout_UseCase')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_Domain_LoginLogout_UseCase AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_Domain_LoginLogout_UseCase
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

SELECT         
    AgentMachine
	, EventMachine
    , CreationTime
    , [UserDomain]= case when eventid in(540) then ClientDomain else
										(case when len(eventid)=3 then  HeaderDomain else TargetDomain end)
								end
    , [UserAccount]= case when eventid in(540) then ClientUser else
											  ( case when len(eventid)=3 then  HeaderUser else TargetUser end)
											  end
											  
    , [UserSID] = case when eventid in(540) then ClientSID else
								 (case when len(eventid)=3 then  HeaderSid else TargetSID end  )
								end 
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
		AND eventid in (528,538,540,551,4624,4634,4647) 
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select item from dbo.fn_DelimitedSplit8K(@AgentMachine,',')) 
					)
		and (case when len(eventid)=3 then string01 else string02 end)<> '3' 
		and right( (case when len(eventid) = 3 then HeaderUser else targetUser end ),1) <>'$'
	)
	AND
	(
		(
			@user_SID <> '' and 
			(
				 @user_SID = '[ALL]'  
				or LTRIM(RTRIM(@user_SID)) = ',' 
				or
				case when eventid in (540) then clientSid
				else
				(case when len(eventid) =3 then headerSid  else targetSID end)
				end 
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
					(case when eventid in (540) then
					ClientUser
					else
					(case 
						when charindex('@',(case when len(eventid) =3 then HeaderUser else targetUser end) )> 0 
							then left((case when len(eventid) =3 then HeaderUser else targetUser end) ,charindex('@',(case when len(eventid) =3 then HeaderUser else targetUser end))-1)
						else (case when len(eventid) =3 then HeaderUser else targetUser end) 
					end )
					end)
						like userAccount.item 
				)
			)
			AND (
				@UserDomain <> '' and
				( 
					@UserDomain = '[ALL]' 
					or
					case when eventid in (540) then
					ClientDomain
					else
					(case when len(eventid) =3 then HeaderDomain else targetDomain end ) 
					end 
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

GRANT EXECUTE ON dbo.[FS_Domain_LoginLogout_UseCase] TO AdtServer
GO

