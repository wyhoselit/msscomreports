
	declare @StartDate datetime
	declare 	@EndDate datetime = NULL
	declare 	@AgentMachine nvarchar(max) = Null
	declare 	@user_SID nvarchar(max) = Null
	declare 	@UserDomain nvarchar(max) = Null
	declare 	@UserAccount nvarchar(max) = NULL
	declare 	@string02 nvarchar(max) = NULL
	declare 	@string02Exclude nvarchar(max) = NULL
	declare 	@string04Exclude nvarchar(max) = NULL
	declare 	@maxrow int = NULL


select @Startdate = '2011/10/1'
select @string02Exclude = 'C:\Windows%'
select @string02 = '%.___'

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
http://www.ultimatewindowssecurity.com/securitylog/encyclopedia/event.aspx?eventid=4663
4663: An attempt was made to access an object
This event documents actual operations performed against files and other objects.  This event is logged between the open (4656) and close (4658) events for the object being opened and can be correlated to those events via Handle ID.  

Hard to join and filter
While event 4656 tells you when the object is initially opened and what type of access was requested at that time; 4656 doesn't give you positive confirmation any of the access permissions were actually exercised.  That is the role of this event.  This event, 4663, is logged the first time one or more of the requested permissions are actually exercised.  If the program repeatedly exercises a permission while the object is open, Windows only logs 4663 the first time.


http://www.ultimatewindowssecurity.com/securitylog/encyclopedia/event.aspx?eventID=4658
After successfully opening an object, a program eventually closes it which is documented by this event.  4658 helps you determine how long the object was open. For this event to be useful you must link it back to the earlier event ID 4656 with the same handle ID.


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

4656
string05 
%%1538="READ_CONTROL" %%4416="ReadData (or ListDirectory)" %%4419="ReadEA" %%4423="ReadAttributes"
%%1538="READ_CONTROL" %%4416="ReadData (or ListDirectory)" %%4419="ReadEA" %%4423="ReadAttributes"	

string09
%%1538="READ_CONTROL": %%1804="Granted by Ownership" %%4416="ReadData (or ListDirectory)": %%1801="Granted by" D:(A;OICIID;FA;;;LA) %%4419="ReadEA": %%1801="Granted by" D:(A;OICIID;FA;;;LA) %%4423="ReadAttributes": %%1801="Granted by" D:(A;OICIID;FA;;;LA)

*/
print @startdate
print @enddate
print @string02
print  @string02Exclude
print @string04Exclude
print @AgentMachine
-- select * from  dbo.fn_DelimitedSplit8K(@string02Exclude,'|') 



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
	APPLY dbo.fn_DelimitedSplit8K(@string02Exclude,'|')  string02Exclude
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@string04Exclude,'|') string04Exclude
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
					@string02Exclude='' or LTRIM(RTRIM(@string02Exclude)) = ',' or 
					NOT (string02  like  string02Exclude.item) 
				)
--			AND NOT
--				(
					--@string04Exclude='' or LTRIM(RTRIM(@string04Exclude)) = ',' or 
--					 [ObjectProgram]   like string04Exclude.item
--				)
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
UNION
	 --4656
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
	APPLY dbo.fn_DelimitedSplit8K(@string02Exclude,'|')  string02Exclude
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@string04Exclude,'|') string04Exclude
	WHERE
			(        
					(CreationTime BETWEEN @StartDate AND @EndDate) 
					AND EventId IN (4656) --,4658 String01 is Security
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
					@string02Exclude='' or LTRIM(RTRIM(@string02Exclude)) = ',' or 
					NOT (string02  like  string02Exclude.item) 
				)
--			AND NOT
--				(
					--@string04Exclude='' or LTRIM(RTRIM(@string04Exclude)) = ',' or 
--					 [ObjectProgram]   like string04Exclude.item
--				)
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

					 
) -- WITH


select 
-- ALLRow
*  From
(
select 
[RowNumber] =  ROW_Number() OVER (PARTITION BY EventMachine ORDER BY CreationTime) 
,[EventMachineTotal] =  Count(EventMachine) OVER (PARTITION BY EventMachine ) 
,[Total] =  Count(EventMachine) OVER () 
, * from 
(
select  AgentMachine, 
					EventMachine , 
					CreationTime, 
					 [UserDomain]  ,
					 [UserAccount], 
					 [UserSID] , 
					 EventId ,
					[ObjectType],
					 [ObjectName]  ,
					 [ObjectProgram]   ,
					 [ObjectAccess]   FROM
ACSData
GROUP BY  AgentMachine, 
					EventMachine , 
					CreationTime, 
					 [UserDomain]  ,
					 [UserAccount], 
					 [UserSID] , 
					 EventId ,
					[ObjectType],
					 [ObjectName]  ,
					 [ObjectProgram]   ,
					 [ObjectAccess] 
) ACSDataGroup

) R where 
(
RowNumber  <= @maxrow
OR @maxrow is null
)


 SET @Error = @@ERROR

  
QuitError:
print @Error  
--return @Error

