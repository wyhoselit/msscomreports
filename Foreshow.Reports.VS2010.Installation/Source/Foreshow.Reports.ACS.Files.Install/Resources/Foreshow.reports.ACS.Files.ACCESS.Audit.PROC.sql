
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2011/11/14
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_FILES_ACCESS', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_FILES_ACCESS;
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_FILES_ACCESS')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_FILES_ACCESS AS RETURN 1')
	END
GO

ALTER
 PROCEDURE FS_FILES_ACCESS
	@StartDate datetime,
	@EndDate datetime = NULL,
	@AgentMachine nvarchar(max) = Null,
	@user_SID nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
	@string02 nvarchar(max) = NULL,
	@string05 nvarchar(max) = NULL,
	@maxrow int = NULL
WITH ENCRYPTION 
AS
BEGIN


-- For Store Procedure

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

   if @user_SID is null set @user_SID = '[ALL]'
 if @UserAccount is null set @UserAccount = ''
 if @UserDomain is null set @UserDomain = ''
 if @string02 is null set @string02 = ''
 if @string05 is null set @string05 = ''
	-- comment: sp_password 
 

print @startdate
print @enddate
print @string02
print  @string05
print @AgentMachine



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
	APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@string02,'|')  string02
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@string05,'|')  string05
	WHERE
			(        
					(CreationTime BETWEEN @StartDate AND @EndDate) 
					AND EventId IN (4663) --,4658 String01 is Security
					AND ( @AgentMachine is null or 
						@AgentMachine = '[ALL]' 
						or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
						)
					--AND (Right(PrimaryUser,1) <> '$') 
					AND String01 = 'File'
			)
				
			 AND 
				(
					@string02 = '' or LTRIM(RTRIM(@string02)) = ',' or 
					 string02   like  string02.item
				)
			 AND 
				(
					@string05 = '' or LTRIM(RTRIM(@string05)) = ',' or 
					 string05   like  string05.item
				)

			AND
				(
					(
						@user_SID <> '' and (
						@user_SID = '[ALL]'   or @user_SID=''
						or LTRIM(RTRIM(@user_SID)) = ',' 
						or
						PrimarySID like include_usersid.item 
						)
					)
					OR 
					(
						 
						(
							 --@UserAccount <> '' and
							( 
								@UserAccount  = '' or @UserAccount = '[ALL]' 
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
							-- @UserDomain <> '' and
							(
							@UserDomain = '' or @UserDomain = '[ALL]' 
							or
							 PrimaryDomain    like userDomain.item 
							)
						)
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

GRANT EXECUTE ON dbo.FS_FILES_ACCESS TO AdtServer
GO
