
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2010/1/15
--608,609,612,624,626-639,641-644,660,4662,4720,4727-4735,4737,4754-4758,4764,4722-4726,4738,4765-4767,4780,4781,4794,5376,5377
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_Domain_Authorization_Changed', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_Domain_Authorization_Changed;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_Domain_Authorization_Changed')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_Domain_Authorization_Changed AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_Domain_Authorization_Changed
	@StartDate datetime,
	@EndDate datetime = NULL,
	@AgentMachine nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
	@targetDomain nvarchar(max) = NULL,
	@targetUser nvarchar(max) = NULL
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


Select 
	AgentMachine,
	EventMachine 
	,CreationTime
	,[UserDomain] = ClientDomain 
	,[UserAccount]=ClientUser 
	,[PrimaryUser] = PrimaryUser	
	,TargetDomain
	,TargetUser
	,EventId 
	,string01
	,string02
	,string03
	,string04
	,string05
	,[string06] =''
	,[string07]=''
	,[string13]=''
	,[string19]=''
  FROM   AdtServer.dvAll5
WHERE         
	(CreationTime BETWEEN @StartDate AND @EndDate) 
	AND 
	(EventId IN (624,626,627,628,629,630,631,632,633,634,635,636,637,638,639,641,643,644,608,609,612,660))
   AND (
	(Right(PrimaryUser,1) <> '$') 
	AND ( Right(ClientUser,1) <> '$') 
	AND ( Right(TargetUser,1) <> '$') 
	) 
	AND
	(
		 (
			@UserAccount is null or @UserAccount = '' or LTRIM(RTRIM(@UserAccount)) = ',' or
			ClientUser IN (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
		)
		AND (
			@UserDomain is null or @UserAccount = '' or LTRIM(RTRIM(@UserDomain)) = ',' or
			ClientDomain IN (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
		)

	)
	AND
	(
		(
		@targetUser is null or @targetUser = '' or
		TargetUser like @targetUser
		)
		AND
		(
			@TargetDomain is null or @TargetDomain = '' or
			TargetDomain like @TargetDomain
		)
	)
UNION

Select 
	AgentMachine,
	EventMachine 
	,CreationTime
	,[UserDomain] =  PrimaryDomain 
	,[UserAccount] = PrimaryUser 
	,[PrimaryUser] = string01
	,TargetDomain
	,TargetUser
	,EventId 
	,string01
	,string02
	,string03
	,string04
	,string05
	,[string06] =''
	,[string07]=''
	,[string13]=''
	,[string19]=''
  FROM   AdtServer.dvAll5
WHERE         
	(CreationTime BETWEEN @StartDate AND @EndDate) 
	AND 
	(EventId IN (4727,4728,4729,4730,4731,4732,4733,4734,4735,4737,4754,4755,4756,4757,4758,4764,4722,4723,4724,4725,4726,4738,4765,4766,4767,4780,4781,4794,5376,5377,4662
	))
    AND (Right(PrimaryUser,1) <> '$') 
	AND ( Right(ClientUser,1) <> '$') 
	AND ( Right(TargetUser,1) <> '$') 
	AND
	(
		(
			@UserAccount is null or LTRIM(RTRIM(@UserAccount)) = '' or
			PrimaryUser IN (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
		)
		AND (
			@UserDomain is null or LTRIM(RTRIM(@UserDomain)) = '' or
			PrimaryDomain IN (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
		)
	)
	AND
	(
		(
		@targetUser is null or @targetUser = '' or
		TargetUser like @targetUser
		)
		AND
		(
			@TargetDomain is null or @TargetDomain = '' or
			TargetDomain like @TargetDomain
		)
	)
UNION
Select 
	AgentMachine,
	EventMachine
	,CreationTime
	,[UserDomain] =  ClientDomain 
	,[UserAccount]= ClientUser 
	,PrimaryUser
	,TargetDomain
	,TargetUser
	,EventId
	,string01
	,string02
	,string03
	,string04
	,string05
	,string06
	,string07
	,string13
	,string19
  FROM   AdtServer.dvAll
WHERE         
	(CreationTime BETWEEN @StartDate AND @EndDate) 
	AND 
	(EventId IN (642))
   AND (
	(Right(PrimaryUser,1) <> '$') 
	AND ( Right(ClientUser,1) <> '$') 
	AND ( Right(TargetUser,1) <> '$') 
	)
	AND
	(
		 (
			@UserAccount is null or LTRIM(RTRIM(@UserAccount)) = '' or
			ClientUser IN (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
		)
		AND (
			@UserDomain is null or LTRIM(RTRIM(@UserDomain)) = '' or
			ClientDomain IN (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
		)
		
	)
	AND
	(
		(
		@targetUser is null or @targetUser = '' or
		TargetUser like @targetUser
		)
		AND
		(
			@TargetDomain is null or @TargetDomain = '' or
			TargetDomain like @TargetDomain
		)
	)
	
UNION
Select 
	AgentMachine,
	EventMachine
	,CreationTime
	,[UserDomain] =  PrimaryDomain 
	,[UserAccount]= PrimaryUser 
	,[PrimaryUser] = string01
	,TargetDomain
	,TargetUser
	,EventId
	,string01
	,string02
	,string03
	,string04
	,string05
	,string06
	,string07
	,string13
	,string19
  FROM   AdtServer.dvAll
WHERE         
	(CreationTime BETWEEN @StartDate AND @EndDate) 
	AND 
	(EventId IN (4720))
   AND (
	(Right(PrimaryUser,1) <> '$') 
	AND ( Right(ClientUser,1) <> '$') 
	AND ( Right(TargetUser,1) <> '$') 
	)
	AND
	(

		 (
			@UserAccount is null or LTRIM(RTRIM(@UserAccount)) = '' or
			PrimaryUser IN (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
		)
		AND (
			@UserDomain is null or LTRIM(RTRIM(@UserDomain)) = '' or
			PrimaryDomain IN (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
		)
	)
	AND
	(
		(
		@targetUser is null or @targetUser = '' or
		TargetUser like @targetUser
		)
		AND
		(
			@TargetDomain is null or @TargetDomain = '' or
			TargetDomain like @TargetDomain
		)
	)
order by CreationTime



 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_Domain_Authorization_Changed] TO AdtServer
GO

