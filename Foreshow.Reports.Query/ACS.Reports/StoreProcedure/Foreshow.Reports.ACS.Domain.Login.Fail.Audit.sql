
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2010/2/11
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_Domain_LoginFail', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_Domain_LoginFail;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_Domain_LoginFail')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_Domain_LoginFail AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_Domain_LoginFail
	@StartDate datetime,
	@EndDate datetime = NULL,
	@AgentMachine nvarchar(max) = Null,
	@user_SID nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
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
		,EventId 
		,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F])
		,PrimaryUser
		,ClientUser
		,String01
		FROM             AdtServer.dvAll5  (NOLOCK)
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
	WHERE       
	(  
		(CreationTime BETWEEN @StartDate AND @EndDate)
		AND ( @AgentMachine is null or 
				@AgentMachine = '[ALL]' 
				or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
				)
		AND EventId IN (529,531,532,533,534,535,539,4625) 
		AND string01<>'3'
		--AND  right( (case when len(eventid)=3 then PrimaryUser else targetUser end )  ,1) <> '$' 
	) -- Event
	AND
		(
			(
				@user_SID <> '' and
				(
					 @user_SID = '[ALL]'  
					or LTRIM(RTRIM(@user_SID)) = ',' 
					or
					case when len(eventid) =3 then PrimarySid  else TargetSID end like include_usersid.item 
				)
			) -- SID
			OR 
			(
				(
					@UserAccount <> '' and
					(
						@UserAccount = '[ALL]' 
						or
						case 
							when charindex('@', ( case when len(eventid) =3 then PrimaryUser else TargetUser end)  )> 0
							 then left( (case when len(eventid) =3 then PrimaryUser else TargetUser end) ,charindex('@',( case when len(eventid) =3 then PrimaryUser else TargetUser end))-1)
							else ( case when len(eventid) =3 then PrimaryUser else TargetUser end) 
						end 
							like userAccount.item 
					)
				) -- User Account
				AND (
					@UserDomain <> '' and
					(
						@UserDomain = '[ALL]' 
						or
						( case when len(eventid) =3 then PrimaryDomain else TargetDomain end)    like userDomain.item 
					)
				) -- Domain
			) -- SID OR (Account and Domain)
		) -- User

) --WITH

select 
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

GRANT EXECUTE ON dbo.[FS_Domain_LoginFail] TO AdtServer
GO

