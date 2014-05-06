
	declare @StartDate datetime
	declare 	@EndDate datetime = NULL
	declare 	@AgentMachine nvarchar(max) = Null
	declare 	@user_SID nvarchar(max) = Null
	declare 	@UserDomain nvarchar(max) = Null
	declare 	@UserAccount nvarchar(max) = NULL
	declare 	@ObjectPath nvarchar(max) = NULL
	declare 	@ObjectAccess nvarchar(max) = NULL
	declare 	@maxrow int = NULL


select @Startdate =DATEADD(dd,-5,GETDATE())
select @ObjectPath = '%.___|%.____'
--select @ObjectAccess = '%delete%|%read%|%write%'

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
 if @ObjectPath is null set @ObjectPath = ''
 if @ObjectAccess is null set @ObjectAccess = ''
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

SELECT     EventMachine AS Computer
					, String01 AS ObjectType
					, String07 AS HandleID, 
                      CASE EventId WHEN 4656 THEN '(4656) Object Open' ELSE '(4663) Object Access Attempted' END AS EventId
                      , String02 AS Path,
					 CreationTime AS DateTime, 
                      CASE ClientLogonId WHEN 0 THEN PrimaryDomain + '\' + PrimaryUser ELSE ClientDomain + '\' + ClientUser END AS [User]
                      , String04 AS Process, 
                      String05 AS Access
FROM         AdtServer.dvAll
WHERE     (EventId = 4656 OR
                      EventId = 4663)

SELECT     EventMachine AS Computer, CASE EventId WHEN 560 THEN String01 ELSE String03 END AS ObjectType, 
                      CASE EventId WHEN 560 THEN String07 ELSE String02 END AS HandleID, 
                      CASE EventId WHEN 560 THEN '(560) Object Open' ELSE '(567) Object Access Attempted' END AS EventId, 
                      CASE EventId WHEN 560 THEN String02 ELSE '' END AS Path, CreationTime AS DateTime, 
                      CASE ClientLogonId WHEN 0 THEN PrimaryDomain + '\' + PrimaryUser ELSE ClientDomain + '\' + ClientUser END AS [User], 
                      CASE EventId WHEN 560 THEN String04 ELSE String05 END AS Process, CASE EventId WHEN 560 THEN String05 ELSE String06 END AS Access
FROM         AdtServer.dvAll
WHERE     (EventId = 560 OR
                      EventId = 567) 
567
http://www.ultimatewindowssecurity.com/securitylog/encyclopedia/event.aspx?eventid=567
http://www.ultimatewindowssecurity.com/securitylog/encyclopedia/event.aspx?eventID=560
In the case of failed access attempts, event 560 is the only event recorded. Note that the accesses listed include all the accesses requested - not just the access types denied. If the access attempt succeeds, later in the log you will find an event ID 562 with the same handle ID which indicates when the user/program closed the object
Object Type: specifies whether the object is a file, folder, registry key, etc.
Object Name: identifies the object of this event - full path name of file.
New Handle ID: When a program opens an object it obtains a handle to the file which it uses in subsequent operations on the object. You can link this event to other events involving the same session of access to this object by the program by looking for events with the same handle ID.

String03 END AS ObjectType
String02 END AS HandleID
String06 END AS Access
CASE EventId WHEN 560 THEN String02 ELSE '' END AS Path

*/
print @startdate
print @enddate
print @ObjectPath
print  @ObjectAccess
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
				--	 ,[HandleId] = String07 
	FROM             AdtServer.dvAll5 ( NOLOCK )
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@ObjectPath,'|')  ObjectPath
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@ObjectAccess,'|')  ObjectAccess
--	CROSS
--	APPLY dbo.fn_DelimitedSplit8K(@string02Exclude,'|')  string02Exclude
--	CROSS
--	APPLY dbo.fn_DelimitedSplit8K(@string04Exclude,'|') string04Exclude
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
					@ObjectPath = '' or LTRIM(RTRIM(@ObjectPath)) = ',' or 
					 string02   like  ObjectPath.item
				)
			 AND 
				(
					@ObjectAccess = '' or LTRIM(RTRIM(@ObjectAccess)) = ',' or 
					 string05   like  ObjectAccess.item
				)
--			AND 
--			(
--					@string02Exclude='' or LTRIM(RTRIM(@string02Exclude)) = ',' or 
--					NOT (string02  like  string02Exclude.item) 
--				)
--			AND NOT
--				(
					--@string04Exclude='' or LTRIM(RTRIM(@string04Exclude)) = ',' or 
--					 [ObjectProgram]   like string04Exclude.item
--				)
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
							--  @UserAccount <> '' and
							( 
								@UserAccount = '' or  @UserAccount = '[ALL]' 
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
							--@UserDomain <> '' and
							(
							@UserDomain =  '' or @UserDomain = '[ALL]' 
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
			CreationTime as '日期', 
						 [UserDomain] + CONVERT(nvarchar, '\')  + CONVERT(nvarchar,	 [UserAccount]) as '登入帳號', 
						 EventMachine as 'Event 電腦名稱' , 
						 [ObjectName] as '存取位置/檔案名稱'  ,
						 [ObjectAccess] as '存取動作'
						
						  From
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
--return @Error

