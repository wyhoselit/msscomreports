--USE [OperationsManagerAC]
--GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/12/29
/*
select top 100 * from AdtServer.dvAll5 with ( NOLOCK ) where eventid in (528, 540 ,4624)
EXEC	 [dbo].[FS_ACS_ServerLogin]
		@StartDate =  '2012/10/5' --dateadd(dd,-2,getdate())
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
--IF OBJECT_ID ( 'dbo.FS_ACS_ServerLogin', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_ACS_ServerLogin;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_ACS_ServerLogin')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_ACS_ServerLogin AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_ACS_ServerLogin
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


-- http://www.mssqltips.com/sqlservertip/2640/sql-server-2012-functions--firstvalue-and-lastvalue/
-- https://www.simple-talk.com/sql/t-sql-programming/solving-complex-t-sql-problems,-step-by-step/
--http://dba.stackexchange.com/questions/28482/how-to-calculate-difference-of-first-row-and-last-row-fields-value-in-each-group


select FirstRow.CreationDate as [Date], FirstRow.EventMachine, FirstRow.TargetUser as FirstUser, FirstRow.CreationTime as FirstUserLogin, LAST.TargetUser as LastUser, LAST.CreationTime as LastUserLogin from 
(

select
F.CreationDate, F.EventMachine, F.TargetUser, F.CreationTime
 from
(
select  
[RowNumber] =  ROW_Number() OVER (PARTITION BY AgentMachine, CONVERT(date, CreationTime ) ORDER BY  CreationTime)

--, [ReverseRowNumber] =  ROW_Number() OVER (PARTITION BY AgentMachine, CONVERT(date, CreationTime ) ORDER BY  CreationTime desc)
,[CreationDate] = CONVERT (date, CreationTime ) 
,* from AdtServer.dvAll5 with ( NOLOCK ) where eventid in (528, 540 ,4624) and targetUser like '%[^$]'

) F
where F.RowNumber = 1
) FirstRow
Left Join
(
select
L.CreationDate, L.EventMachine, L.TargetUser, L.CreationTime
 from
(
select  
[RowNumber] =  ROW_Number() OVER (PARTITION BY AgentMachine, CONVERT(date, CreationTime ) ORDER BY  CreationTime desc)

,[CreationDate] = CONVERT (date, CreationTime ) 
,* from AdtServer.dvAll5 with ( NOLOCK ) where eventid in (528, 540 ,4624) and targetUser like '%[^$]'

) L
where L.RowNumber = 1
) LAST on LAST.CreationDate = FirstRow.CreationDate and LAST.EventMachine = FirstRow.EventMachine

order by Last.CreationDate, last.EventMachine


 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_ACS_ServerLogin] TO AdtServer
GO

