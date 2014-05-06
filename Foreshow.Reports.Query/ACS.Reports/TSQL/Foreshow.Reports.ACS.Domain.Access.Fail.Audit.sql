
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2010/1/15
-- 560,562-565,567-572,4656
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
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
	@string02Exclude nvarchar(max) = NULL,
	@string04Exclude nvarchar(max) = NULL
--WITH ENCRYPTION 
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



SELECT  AgentMachine, 
				EventMachine , 
				CreationTime, 
                 [UserDomain] =     PrimaryDomain ,
				 [UserAccount]  =  PrimaryUser, 
                 EventId ,
				 [ObjectName] = string02,
				 [ObjectProgram] = string04,
				 [ObjectAccess] = string05
FROM             AdtServer.dvAll5
WHERE        
			(CreationTime BETWEEN @StartDate AND @EndDate) 
			AND EventId IN (560,562,563,564,565,567,568,569,570,571,572,4656)
			AND [S/F]='F' 
			AND (Right(PrimaryUser,1) <> '$') 
			AND ( Right(ClientUser,1) <> '$') 
			AND ( Right(TargetUser,1) <> '$') 
			AND (Right(HeaderUser,1) <> '$' )
			AND ( Right(PrimaryUser,7) <> 'SERVICE') 
			AND (Right(ClientUser,7)  <> 'SERVICE') 
			AND (Right(TargetUser,7)  <> 'SERVICE')  
			AND (Right(HeaderUser,7)  <> 'SERVICE')  
			AND
			(
				 (
					@UserAccount is null or @UserAccount = '' or LTRIM(RTRIM(@UserAccount)) = ',' or
					PrimaryUser IN (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
				)
				AND (
					@UserDomain is null or @UserAccount = '' or LTRIM(RTRIM(@UserDomain)) = ',' or
					PrimaryDomain IN (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
				)

			)		 
		AND 
			(
				@string02Exclude is null or @string02Exclude='' or LTRIM(RTRIM(@string02Exclude)) = ',' or 
				String02 not in (select txt_value from dbo.fn_ParseText2Table(@string02Exclude,'||') )
			)
		AND
			(
				@string04Exclude is null or @string04Exclude='' or LTRIM(RTRIM(@string04Exclude)) = ',' or 
				string04 not in  (select txt_value from dbo.fn_ParseText2Table(@string04Exclude,'||') )
			)
	ORDER BY  CreationTime

 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_Domain_Access_Fail] TO AdtServer
GO

