
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/6/13
-- =============================================
/*
EXEC	 [dbo].[FS_ACS_FILE_ACCESS]
		@StartDate =  '2012/10/2' --dateadd(dd,-2,getdate()),
		,@EndDate =  '2012/10/5' --dateadd(dd,0,getdate()),
		,@EventMachine = NULL -- 'SCOM%' -- NULL
		,@user_SID = NULL --N'S-_-0-0' -- N'%18' --'[N/A]' --N'<ALL>'
		,@UserDomain = NULL --'FORE%,slow%' --NULL --NULL
		,@UserAccount = ''  --'slowhand%' -- NULL --'Admin%'-- 'Admin%,slow%' --NULL
		,@ObjectName  = NULL
		,@ProgramName  = NULL
			,@maxrow = 100
*/
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_ACS_FILE_ACCESS')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_ACS_FILE_ACCESS AS RETURN 1')
	END
GO

ALTER
 PROCEDURE FS_ACS_FILE_ACCESS
	@StartDate datetime,
	@EndDate datetime = NULL,
	@EventMachine nvarchar(max) = Null,
	@user_SID nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
	@ObjectName nvarchar(max) = NULL,
	@AccessType nvarchar(max) = NULL,
	@maxrow int = NULL
WITH ENCRYPTION 
AS
BEGIN


-- For Store Procedure

	set nocount on
  DECLARE @Error int
  DECLARE @ExecError int
  
  DECLARE @maxview int
  DECLARE @hostview int
  
  select @maxview = 5 , @hostview =3
  
  
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  
--remove hour min sec....
if @EndDate is null 
	set @EndDate = GETDATE()
	
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

 
	-- comment: sp_password 
 



;WITH ACSData AS
		(
	--4663
	SELECT ID, AgentMachine, 
					EventMachine , 
					CreationTime, 
					 [UserDomain] =     PrimaryDomain ,
					 [UserAccount]  = PrimaryUser, 
					 [UserSID] = PrimarySID, 
					 EventId ,
					[ObjectType] = String01,
					 [ObjectName] = string02  ,
					 [ObjectProgram] = String04  ,
					 [ObjectAccess] = string05
				--	 ,[HandleId] = String07 
	FROM             AdtServer.dvAll5 ( NOLOCK )
	CROSS
	APPLY dbo.FS_ACS_FILE_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.FS_ACS_FILE_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.FS_ACS_FILE_DelimitedSplit8K(@UserDomain,',') userDomain
	CROSS
		APPLY dbo.FS_ACS_FILE_DelimitedSplit8K(@EventMachine,',') MachineFilter
	CROSS
	APPLY dbo.FS_ACS_FILE_DelimitedSplit8K(@ObjectName,'|')  ObjectName
	CROSS
	APPLY dbo.FS_ACS_FILE_DelimitedSplit8K(@AccessType,'|')  AccessType
	WHERE
			(        
					(CreationTime BETWEEN @StartDate AND @EndDate) 
					AND EventId IN (4663) --,4658 String01 is Security
					AND 
					( 
						@EventMachine is null 
							or @EventMachine = ''
							or CHARINDEX('<ALL>', @EventMachine )>0
							or EventMachine like MachineFilter.Item
					)
					AND String01 = 'File'
			)
				
			 AND 
				(
					@ObjectName = '' or @ObjectName is NULL or LTRIM(RTRIM(@ObjectName)) = '|' or 
					 string02   like  ObjectName.item
				)
			 AND 
				(
					@AccessType = '' or @AccessType is NULL or LTRIM(RTRIM(@AccessType)) = '|' or 
					 string05   like  AccessType.item
				)
	AND
		(
			(
				 CHARINDEX('<ALL>', @user_SID )>0
				or CHARINDEX('<N/A>', @user_SID )>0
				or @user_SID = ''
				or @user_SID is null
				or
				case when len(eventid) =3 then ClientSid  else PrimarySID end like include_usersid.item 
			)
			AND
			(
				CHARINDEX('<ALL>', @UserAccount )>0
				or @UserAccount = ''
				or @UserAccount is null
				or
				case 
								when charindex('@', ( case when len(eventid) =3 then ClientUser else PrimaryUser end)  )> 0
								 then left( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,charindex('@',( case when len(eventid) =3 then ClientUser else PrimaryUser end))-1)
								else ( case when len(eventid) =3 then ClientUser else PrimaryUser end) 
							end 
								like userAccount.item 
					
					
			)
			AND
			(
					CHARINDEX('<ALL>', @UserDomain )>0
					or @UserDomain = ''
					or @UserDomain  is null
					or
					case when len(eventid) =3 then ClientDomain else PrimaryDomain end
					   like userDomain.item 
				)
		)
		
					 
) -- WITH
--FOR XML PATH('') 

select 
-- ALLRow
*  From
(
select 
[RowNumber] =  ROW_Number() OVER (PARTITION BY EventMachine ORDER BY CreationTime) 
,[EventMachineTotal] =  Count(EventMachine) OVER (PARTITION BY EventMachine ) 
,[Total] =  Count(EventMachine) OVER () 
, *
 from 
( 
	select  AgentMachine, 
						EventMachine , 
						 [UserDomain]  ,
						 [UserAccount], 
						 [UserSID] , 
						 EventId ,
						CreationTime, 
						 [ObjectName]  ,
						 [ObjectProgram]   ,
						 [ObjectAccess]
						--,[HandleId]
							FROM
	ACSData
	GROUP BY  AgentMachine, 
						EventMachine , 
						CreationTime, 
						 [UserDomain]  ,
						 [UserAccount], 
						 [UserSID] , 
						 EventId ,
						 [ObjectName]  ,
						 [ObjectProgram]   ,
						 [ObjectAccess]
						--,[HandleId]  
						
	) ACSDataGroup

) R where 
(
RowNumber  <= @maxrow
OR @maxrow is null
)
Order by CreationTime

 SET @Error = @@ERROR

  
QuitError:
print @Error  
return @Error

END
GO

GRANT EXECUTE ON dbo.FS_ACS_FILE_ACCESS TO AdtServer
GO
