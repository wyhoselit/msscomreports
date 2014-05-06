
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/4/16
--608,609,612,624,626-639,641-644,4720,4727-4735,4737,4741,47424754-4758,4764,4722-4726,4738,4765-4767,4780,4781,4794,5376,5377
/*

EXEC	 [dbo].[FS_ACS_Domain_Authorization_Changed]	
		@StartDate =  '2012/9/27' --dateadd(dd,-2,getdate())
		,@EndDate =  '2014/10/4' --dateadd(dd,0,getdate())
		,@EventMachine = NULL --'ROGZIQ\ROGK-K13$,ROGZIQ\ROG$'
		,@user_SID = '%' -- '<ALL>'
		,@UserDomain = NULL -- '<ALL>'
		,@UserAccount = '%[^$]' --'Admin%,Anony%' -- ''
		,@target_SID =  '' -- 'S-1-5-21-%' --NULL -- '<ALL>'
		,@targetDomain ='' --'FORESHOWLAB.HSINCHU'  --  '<ALL>'
		,@targetUser = ''--'Am%,nwork%'
		,@maxrow = 100
GO
*/

-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_ACS_Domain_Authorization_Changed')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_ACS_Domain_Authorization_Changed AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_ACS_Domain_Authorization_Changed
	@StartDate datetime,
	@EndDate datetime = NULL,
	@EventMachine nvarchar(max) = Null,
	@user_SID nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
	@target_SID nvarchar(max) = NULL,
	@targetDomain nvarchar(max) = NULL,
	@targetUser nvarchar(max) = NULL,
	@maxrow int = NULL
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

  DECLARE @maxview int
  DECLARE @hostview int
  
  select @maxview = 5 , @hostview =3
  
  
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
print  @StartDate
Print  @EndDate 
  
;WITH ACSData AS
			(
	/*From Header Filter TargetUser*/
	Select 
		AgentMachine,
		EventMachine 
		,CreationTime
		,[UserSID] =(case when len(eventid)=3 then ClientSID else PrimarySID end) 
		,[UserDomain] =(case when len(eventid)=3 then ClientDomain else PrimaryDomain end) 
		,[UserAccount]=(case when len(eventid)=3 then ClientUser else PrimaryUser end)   
		,[PrimaryUser] =PrimaryUser
		,TargetSID
		,TargetDomain
		,TargetUser
		,EventId 
		,[S/F]
		,string01 =''
		,string02 =''
		,string03 =''
		,string04 =''
		,string05 =''
		,[string06] =''
		,[string07]=''
		,[string13]=''
		,[string19]=''
	  FROM   AdtServer.dvHeader (NOLOCK)
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@user_SID,',') include_usersid
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@UserAccount,',') userAccount
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@UserDomain,',') userDomain
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@target_SID,',') include_targetsid
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@targetUser,',') targetUser
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@targetDomain,',') targetDomain
	CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@EventMachine,',') MachineFilter
	WHERE         
	(
		(CreationTime BETWEEN @StartDate AND @EndDate) 
		AND 
			EventId IN(
							608,609
							,612
							,624,626,627,628,629
							,630,631,634,635,636,637,638,639
							,641,643,644
							/*PrimaryDomain, PrimaryUser*/
							,4722,4723,4724,4725,4726
							,4730,4731,4734,4735
							,4754,4755,4758
							,4764,4765,4766,4767
							,4780,4781
							,4794
							,5376,5377
						)
		AND 
					( 
						@EventMachine is null 
							or @EventMachine = ''
							or CHARINDEX('<ALL>', @EventMachine ) >0
							or EventMachine like MachineFilter.Item
					)
	   --AND (
				--Right( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,1) <> '$'
		--		) 
	) -- Filter Event

	AND
	(
		(
			 CHARINDEX('<ALL>', @user_SID )>0
			or CHARINDEX('<N/A>',  @user_SID) >0
			or @user_SID = ''
			or @user_SID is null
			or
				case when len(eventid) =3 then ClientSid  else PrimarySID end like include_usersid.item 
					)
		AND
		(
			CHARINDEX('<ALL>',  @UserAccount  )>0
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
	
	AND
	(
		(
			 CHARINDEX('<ALL>', @target_SID )>0
			or CHARINDEX('<N/A>', @target_SID)>0
			or @target_SID = ''
			or @target_SID is null
			or
				targetSID like include_targetsid.item 
					)
		AND
		(
			CHARINDEX('<ALL>', @targetUser )>0
			or @targetUser = ''
			or @targetUser is null
			or
			case 
						when charindex('@',targetUser )> 0 
						then left( targetSID ,charindex('@',targetUser)-1)
						else targetUser
					end 
				like targetUser.item 
				
				
		)
		AND
		(
				CHARINDEX('<ALL>', @targetDomain)>0
				or @targetDomain = ''
				or @targetDomain  is null
				or
				targetDomain 
								   like targetDomain.item 
			)
	)
	
	
	UNION
		/*FROM ALL5
		4727
			string02
		4737
			string02
		4728,4729
			string01*/
		Select 
		AgentMachine,
		EventMachine 
		,CreationTime
		,[UserSID] =(case when len(eventid)=3 then ClientSID else PrimarySID end) 
		,[UserDomain] =(case when len(eventid)=3 then ClientDomain else PrimaryDomain end) 
		,[UserAccount]=(case when len(eventid)=3 then ClientUser else PrimaryUser end)   
		,[PrimaryUser] =PrimaryUser
		,TargetSID
		,TargetDomain
		,TargetUser
		,EventId 
		,[S/F]
		,string01
		,string02 
		,string03
		,string04 
		,string05
		,[string06] =''
		,[string07]=''
		,[string13]=''
		,[string19]=''
	  FROM   AdtServer.dvAll5 (NOLOCK)
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@UserDomain,',') userDomain
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@target_SID,',') include_targetsid
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@targetUser,',') targetUser
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@targetDomain,',') targetDomain
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@EventMachine,',') MachineFilter
	WHERE         
	(
		(CreationTime BETWEEN @StartDate AND @EndDate) 
		AND 
		EventId IN (
			632,633	/*string01*/ 
			,660 /*New*/
			,4727,4737	/*string02*/ 
			/*string01*/
			,4728,4729	 
			,4732,4733 
			,4756,4757
		)
		AND 
		( 
			@EventMachine is null 
				or @EventMachine = ''
				or CHARINDEX('<ALL>', @EventMachine )>0
				or EventMachine like MachineFilter.Item
		)
	   --AND ( Right( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,1) <> '$') 
	) -- Filter Event Id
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
	
	AND
	(
		(
			 CHARINDEX('<ALL>', @target_SID )>0
			or @target_SID like '%[N/A]%'
			or @target_SID = ''
			or @target_SID is null
			or
			
				targetSID like include_targetsid.item 
					)
		AND
		(
			CHARINDEX('<ALL>', @targetUser )>0
			or @targetUser = ''
			or @targetUser is null
			or
				case when eventid in (	4727,4737) then string02
				else string01
				end
				like targetUser.item 
			or
				case 
					when charindex('@',targetUser )> 0 
					then left( targetUser ,charindex('@',targetUser)-1)
					else targetUser
				end 
				like targetUser.item 		
				
				
		)
		AND
		(
				CHARINDEX('<ALL>', @targetDomain)>0
				or @targetDomain = ''
				or @targetDomain  is null
				or
				targetDomain 
								   like targetDomain.item 
			)
	)
		
		/*
		FROM ALL
		642
			string03 & vbCrLf &string05  & vbCrLf &string13
		4720
			string03 & vbCrLf & string05 & string07 & vbCrLf & string13 & vbCrLf & string19 & vbCrLf
		4738
			程盞絏砞﹚: & string03 & vbCrLf & ㄏノ眀め北: & string05 & vbCrLf &眀めΤ戳: & string13 
			*/
			
		UNION
		
		Select 
		AgentMachine,
		EventMachine 
		,CreationTime
		,[UserSID] =(case when len(eventid)=3 then ClientSID else PrimarySID end) 
		,[UserDomain] =(case when len(eventid)=3 then ClientDomain else PrimaryDomain end) 
		,[UserAccount]=(case when len(eventid)=3 then ClientUser else PrimaryUser end)   
		,[PrimaryUser] =PrimaryUser
		,TargetSID
		,TargetDomain
		,TargetUser
		,EventId 
		,[S/F]
		,string01 
		,string02
		,string03
		,string04
		,string05 
		,[string06]
		,[string07]
		,[string13]
		,[string19]
	  FROM   AdtServer.dvALL (NOLOCK)
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@UserDomain,',') userDomain
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@target_SID,',') include_targetsid
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@targetUser,',') targetUser
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@targetDomain,',') targetDomain
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@EventMachine,',') MachineFilter
	WHERE         
	(
		(CreationTime BETWEEN @StartDate AND @EndDate) 
		AND 
			EventId IN (
					642 /*		string03 & vbCrLf &string05  & vbCrLf &string13*/
					,4720		/*string03 & vbCrLf & string05 & string07 & vbCrLf & string13 & vbCrLf & string19 & vbCrLf*/
					,4738 /*程盞絏砞﹚: & string03 & vbCrLf & ㄏノ眀め北: & string05 & vbCrLf &眀めΤ戳: & string13 */
					,4741/* Computer Account Create*/
					,4742/*ComputerAccount Changed*/
					)
		AND 
		( 
			@EventMachine is null 
				or @EventMachine = ''
				or CHARINDEX('<ALL>', @EventMachine)>0
				or EventMachine like MachineFilter.Item
		)
	   --AND (Right( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,1) <> '$') 
	) -- EVENT ID

AND
	(
		(
			 CHARINDEX('<ALL>', @user_SID)>0
			or CHARINDEX('<N/A>', @user_SID)>0
			or @user_SID = ''
			or @user_SID is null
			or
			case when len(eventid) =3 then ClientSid  else PrimarySID end like include_usersid.item 
		)
		AND
		(
			CHARINDEX('<ALL>', @UserAccount)>0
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
				CHARINDEX('<ALL>', @UserDomain)>0
				or @UserDomain = ''
				or @UserDomain  is null
				or
				case when len(eventid) =3 then ClientDomain else PrimaryDomain end
				   like userDomain.item 
			)
	)
	
	AND
	(
		(
			 CHARINDEX('<ALL>', @target_SID)>0
			or CHARINDEX('<N/A>', @target_SID)>0
			or @target_SID = ''
			or @target_SID is null
			or
			targetSID like include_targetsid.item 
					)
		AND
		(
			CHARINDEX('<ALL>', @targetUser )>0
			or @targetUser = ''
			or @targetUser is null
			or
			case 
								when charindex('@',targetUser )> 0 
								then left( targetSID ,charindex('@',targetUser)-1)
								else targetUser
							end 
							like targetUser.item 	
				
				
		)
		AND
		(
				CHARINDEX('<ALL>', @targetDomain )>0
				or @targetDomain = ''
				or @targetDomain  is null
				or
				targetDomain 
								   like targetDomain.item 
			)
	)
	
) --WITH

--select * from ACSData

  
select 
	AgentMachine
	=CASE
		when  R.DR <= @hostview then
	   AgentMachine
	   ELSE
		 case  when  CHARINDEX('.',  AgentMachine  )>0 then LEFT(AgentMachine,CHARINDEX('.',  AgentMachine  ) -1) + '@Foreshow.trial'
				 else AgentMachine  + '@Foreshow.trial'
		end
	END
,		EventMachine  
=CASE
		when  R.DR <= @hostview then
	   EventMachine
	   ELSE
		case  when  CHARINDEX('.',  EventMachine  )>0 then LEFT(EventMachine,CHARINDEX('.',  EventMachine  ) -1) + '@Foreshow.trial'
				 else EventMachine  + '@Foreshow.trial'
		end
	END
		,CreationTime
		,[UserSID] 
		,[UserDomain] 
		,[UserAccount]
		,[PrimaryUser] 
		,TargetSID
		,TargetDomain
		,TargetUser
		,EventId 
		,EventDesc = dbo.FS_ACS_EVENTDESCRIPTION(EventId,[S/F]) 
		,string01 
		,string02
		,string03
		,string04
		,string05 
		,[string06]
		,[string07]
		,[string13]
		,[string19]
		,[EventMachineTotal] 
		,[Total] 
  From
(
select 
[RowNumber] =  ROW_Number() OVER (PARTITION BY EventMachine ORDER BY CreationTime) 
,DR = DENSE_RANK()  over 	(ORDER by EventMachine ) 
,[EventMachineTotal] =  Count(EventMachine) OVER (PARTITION BY EventMachine ) 
,[Total] =  Count(EventMachine) OVER () 
, * from ACSData
) R where 
(
RowNumber  <= @maxrow
OR @maxrow is null
)
and R.DR <= @maxview


 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_ACS_Domain_Authorization_Changed] TO AdtServer
GO

