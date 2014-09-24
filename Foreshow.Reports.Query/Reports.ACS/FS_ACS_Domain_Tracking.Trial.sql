
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/9/24
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_ACS_Domain_Tracking', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_ACS_Domain_Tracking;
/*
528,538,540,551,
562,560,563,564,566,
608,609,
612,
624,626,627,628,629,
630,631,632,633,634,635,636,637,638,639,
641,642,643,644,
660,
4624,
4634,
4647,
4656,
4662,
4720,4722,4723,4724,4725,4726,4727,4728,4729,
4730,4731,4732,4733,4734,4735,4737,4738,
4754,4755,4756,4757,4758,
4764,4765,4766,4767,
4780,4781,
4794,
5376,5377


*/

--528,538,540,551,560,562-564,566,608,609,612,624,626-639,641,644,660,4624,4662,4634,4647,4656,4720,4722-4735,4737,4738,4754-4758,4764,4765,4766,4767,4780,4781,4794,5376,5377
/*
EXEC	 [dbo].[FS_ACS_Domain_Tracking]
		@StartDate =  '2012/10/5' --dateadd(dd,-2,getdate()),
		,@EndDate =  '2012/10/6' --dateadd(dd,0,getdate()),
		,@EventMachine = NULL
		,@user_SID = NULL -- '%500'
		,@UserDomain = NULL
		,@UserAccount = '%[^$]' --NULL
		,@target_SID = NULL -- N''
		,@targetDomain = NULL -- '<ALL>'
		,@targetUser = '%[^$]'  --NULL -- N'<ALL>'
		 ,@LoginType  = '2,8,10,3' --NULL
		,@maxrow = NULL

*/
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_ACS_Domain_Tracking')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_ACS_Domain_Tracking AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_ACS_Domain_Tracking
	@StartDate datetime,
	@EndDate datetime = NULL,
	@EventMachine nvarchar(max) = Null,
	@user_SID nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
	@target_SID nvarchar(max) = NULL,
	@targetDomain nvarchar(max) = NULL,
	@targetUser nvarchar(max) = NULL,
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

  
  DECLARE @maxview int
  DECLARE @hostview int
  
  select @maxview = 12 , @hostview = 10
 /*
FS_Domain_Authorization_Changed
	ClientDomain , ClientUser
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
		*/
		
;WITH ACSData AS
	(
	Select AgentMachine, EventMachine
		,CreationTime
		,[UserSID] =(case when len(eventid)=3 then ClientSID else PrimarySID end) 
		,[UserDomain] =(case when len(eventid)=3 then ClientDomain else PrimaryDomain end) 
		,[UserAccount]=(case when len(eventid)=3 then ClientUser else PrimaryUser end)   
		,TargetSID
		,TargetDomain
		,TargetUser
		,EventId
		,EventDesc = dbo.FS_ACS_EVENTDESCRIPTION(EventId,[S/F]) 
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
				or CHARINDEX('[ALL]', @EventMachine ) > 0
				or EventMachine like MachineFilter.Item
		)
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
	) -- Filter User
	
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
	)-- Filter Target User
	
	UNION
	/*
	targetUser;String01
		異動對象
			targetUser
		異動人員
			string01
		660
		FS_Domain_Authorization_Changed
			4728, 4729,4732, 4733, 
			,4756, 4757
			632, 633
			4727,4737
				 異動對象: & targetUser & vbCrLf & string02 & vbCrLf
				*/ 

		/*FROM ALL5
		4727
			string02
		4737
			string02
		4728,4729
			string01*/
	Select AgentMachine, EventMachine
		,CreationTime
		,[UserSID] =(case when len(eventid)=3 then ClientSID else PrimarySID end) 
		,[UserDomain] =(case when len(eventid)=3 then ClientDomain else PrimaryDomain end) 
		,[UserAccount]=(case when len(eventid)=3 then ClientUser else PrimaryUser end)   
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
				or CHARINDEX('[ALL]', @EventMachine ) > 0
				or EventMachine like MachineFilter.Item
		)
	 --  AND ( Right( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,1) <> '$') 
	) -- Filter Event Id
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
	)-- Filter User
	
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
	)-- Filter Target User
	
		/*
		560,562,563,564,566,4662
		
		FS_Domain_Access_Fail
		560, 
			物件名稱: & string02 & vbCrLf & 存取物件程式: &  string04 & vbCrLf & 存取權限: &  string05 
		4656
			 物件名稱: & string02 & vbCrLf & 存取權限: &  string05 
	New
		562,563,564
			物件名稱: & string02 & vbCrLf & 存取物件程式: &  string04 & vbCrLf & 存取權限: &  string05 
			562:Description	Handle Closed: Object Server: %1 Handle ID: %2  Process ID: %3
		566, 4662
			物件型態: & string01 & vbCrLf & 物件名稱: &  string02 & vbCrLf & 修改屬性: & string03 
		*/
	UNION

	Select AgentMachine, EventMachine
		,CreationTime
		,[UserSID] =(case when len(eventid)=3 then HeaderSID else PrimarySID end) 
		,[UserDomain] =(case when len(eventid)=3 then HeaderDomain else PrimaryDomain end) 
		,[UserAccount]=(case when len(eventid)=3 then HeaderUser else PrimaryUser end)   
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
		AND EventId IN (560,562,563,564,566,4662,4656)
		AND 
		( 
			@EventMachine is null 
				or @EventMachine = ''
				or CHARINDEX('[ALL]', @EventMachine ) > 0
				or EventMachine like MachineFilter.Item
		)
		AND [S/F]='S' 
	--	AND (Right( (case when len(eventid)=3 then HeaderUser else PrimaryUser end)    ,1) <> '$') 
	) -- WHERE

AND
	(
		(
			 CHARINDEX('<ALL>', @user_SID )>0
			or CHARINDEX('<N/A>',  @user_SID) >0
			or @user_SID = ''
			or @user_SID is null
			or
			(case when len(eventid)=3 then HeaderSID else PrimarySID end )
				  like include_usersid.item 
					)
		AND
		(
			CHARINDEX('<ALL>',  @UserAccount  )>0
			or @UserAccount = ''
			or @UserAccount is null
			or
			case
				when charindex('@', ( case when len(eventid) =3 then HeaderUser else PrimaryUser end)  )> 0
				 then left( (case when len(eventid) =3 then HeaderUser else PrimaryUser end) ,charindex('@',( case when len(eventid) =3 then HeaderUser else PrimaryUser end))-1)
				else ( case when len(eventid) =3 then HeaderUser else PrimaryUser end)
			end
				like userAccount.item 
				
		)
		AND
		(
				CHARINDEX('<ALL>', @UserDomain )>0
				or @UserDomain = ''
				or @UserDomain  is null
				or
				case when len(eventid) =3 then HeaderDomain else PrimaryDomain end   
				   like userDomain.item 
			)
	)-- Filter User
	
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
			or
						string02		/*物件名稱*/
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
	)-- Filter Target User
	
		/*
		FS_Domain_Authorization_Changed
		
		FROM ALL
		642
			string03 & vbCrLf &string05  & vbCrLf &string13
		4720
			string03 & vbCrLf & string05 & string07 & vbCrLf & string13 & vbCrLf & string19 & vbCrLf
		4738
			最近的密碼設定: & string03 & vbCrLf & 使用者帳戶控制: & string05 & vbCrLf &帳戶有效期: & string13 
			*/
			
	UNION
		
		Select 
		AgentMachine, EventMachine
		,CreationTime
		,[UserSID] =(case when len(eventid)=3 then ClientSID else PrimarySID end) 
		,[UserDomain] =(case when len(eventid)=3 then ClientDomain else PrimaryDomain end) 
		,[UserAccount]=(case when len(eventid)=3 then ClientUser else PrimaryUser end)   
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
					,4738 /*最近的密碼設定: & string03 & vbCrLf & 使用者帳戶控制: & string05 & vbCrLf &帳戶有效期: & string13 */
					)
		AND 
		( 
			@EventMachine is null 
				or @EventMachine = ''
				or CHARINDEX('[ALL]', @EventMachine ) > 0
				or EventMachine like MachineFilter.Item
		)
	--   AND (Right( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,1) <> '$') 
	) -- EVENT ID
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
	)-- Filter User
	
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
	)-- Filter Target User
	
	
	/*
	528,538,551
	Login Logout
	*/

	UNION
	Select AgentMachine, EventMachine
		,CreationTime
		,[UserSID] = HeaderSID 
		,[UserDomain] =HeaderDomain
		,[UserAccount]=HeaderUser  
		,TargetSID = ''
		,TargetDomain= ''
		,TargetUser= ''
		,EventId
		,EventDesc = dbo.FS_ACS_EVENTDESCRIPTION(EventId,[S/F]) 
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
		APPLY dbo.FS_ACS_DelimitedSplit8K(@EventMachine,',') MachineFilter
	WHERE 
	(        
		(CreationTime BETWEEN @StartDate AND @EndDate ) 
		AND eventid in (528,538,551) 
		AND 
		( 
			@EventMachine is null 
				or @EventMachine = ''
				or CHARINDEX('[ALL]', @EventMachine ) > 0
				or EventMachine like MachineFilter.Item
		)
	AND ( @LoginType is null or 
				@LoginType = '' or
				@LoginType = '[ALL]' 
				or @LoginType = '-1'
				or String01 in (select Int_Value from dbo.FS_ACS_ParseText2Table(@LoginType,',') ) 
				)
	--	and right(  HeaderUser,1) <>'$'
	) -- Event
AND
	(
		(
			 CHARINDEX('<ALL>', @user_SID )>0
			or CHARINDEX('<N/A>',  @user_SID) >0
			or @user_SID = ''
			or @user_SID is null
			or headerSid 
					 like include_usersid.item 
		)
		AND
		(
			CHARINDEX('<ALL>',  @UserAccount  )>0
			or @UserAccount = ''
			or @UserAccount is null
			or
			case 
							when charindex('@', HeaderUser )> 0 
								then left( HeaderUser ,charindex('@', HeaderUser)-1)
							else HeaderUser  
						end
							like userAccount.item 
				
				
		)
		AND
		(
				CHARINDEX('<ALL>', @UserDomain )>0
				or @UserDomain = ''
				or @UserDomain  is null
				or HeaderDomain
							  like userDomain.item 
			)
	)-- Filter User
	--540
	UNION

	Select AgentMachine, EventMachine
		,CreationTime
		,[UserSID] = ClientSID 
		,[UserDomain] =ClientDomain
		,[UserAccount]=ClientUser  
		,TargetSID= ''
		,TargetDomain= ''
		,TargetUser= ''
		,EventId
		,EventDesc = dbo.FS_ACS_EVENTDESCRIPTION(EventId,[S/F]) 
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
		APPLY dbo.FS_ACS_DelimitedSplit8K(@EventMachine,',') MachineFilter
	WHERE 
	(        
		(CreationTime BETWEEN @StartDate AND @EndDate ) 
		AND eventid in (540) 
		AND 
			(
				EventId IN (529,530,531,532,533,534,535,537,539)
				OR (EventId = 4625 and string03 = '0xc000006d' )
			)
		AND ( @LoginType is null or 
				@LoginType = '' or
				@LoginType = '[ALL]' 
				or @LoginType = '-1'
				or String01 in (select Int_Value from dbo.FS_ACS_ParseText2Table(@LoginType,',') ) 
				)
	--	and right(ClientUser,1) <>'$'
	) -- Event
AND
	(
		(
			 CHARINDEX('<ALL>', @user_SID )>0
			or CHARINDEX('<N/A>',  @user_SID) >0
			or @user_SID = ''
			or @user_SID is null
			or
			clientSid
					 like include_usersid.item 
		)
		AND
		(
			CHARINDEX('<ALL>',  @UserAccount  )>0
			or @UserAccount = ''
			or @UserAccount is null
			or
			(case 
					when charindex('@',ClientUser)> 0 
						then left(ClientUser,charindex('@',ClientUser)-1)
					else ClientUser
				end )
						like userAccount.item 
				
				
		)
		AND
		(
				CHARINDEX('<ALL>', @UserDomain )>0
				or @UserDomain = ''
				or @UserDomain  is null
				or
							ClientDomain
							  like userDomain.item  
			)
	)-- Filter User
	
	UNION
	--4624,4634,4647
	SELECT         
	 AgentMachine, EventMachine
		,CreationTime
		,[UserSID] = TargetSID 
		,[UserDomain] =TargetDomain
		,[UserAccount]=TargetUser  
		,TargetSID= ''
		,TargetDomain= ''
		,TargetUser= ''
		,EventId
		,EventDesc = dbo.FS_ACS_EVENTDESCRIPTION(EventId,[S/F]) 
		,string01
		,string02 
		,string03
		,string04 
		,string05
		,[string06] =''
		,[string07]=''
		,[string13]=''
		,[string19]=''
	FROM             AdtServer.dvAll5  ( NOLOCK )
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.FS_ACS_DelimitedSplit8K(@UserDomain,',') userDomain
		CROSS
		APPLY dbo.FS_ACS_DelimitedSplit8K(@EventMachine,',') MachineFilter
	WHERE 
	(        
		(CreationTime BETWEEN @StartDate AND @EndDate ) 
		AND eventid in (4624,4634,4647) 
		AND 
			( 
				@EventMachine is null 
					or @EventMachine = ''
					or CHARINDEX('<ALL>', @EventMachine ) >0
					or EventMachine like MachineFilter.Item
			)
		AND ( @LoginType is null or 
			@LoginType = '' or
			@LoginType = '<ALL>' 
			or @LoginType = '-1'
			or String02 in (select Int_Value from dbo.FS_ACS_ParseText2Table(@LoginType,',') ) 
			)
	) -- Event

AND
	(
		(
			 CHARINDEX('<ALL>', @user_SID )>0
			or CHARINDEX('<N/A>',  @user_SID) >0
			or @user_SID = ''
			or @user_SID is null
			or
			targetSID 
					 like include_usersid.item 
		 )
		AND
		(
			CHARINDEX('<ALL>',  @UserAccount  )>0
			or @UserAccount = ''
			or @UserAccount is null
			or
			(case 
				when charindex('@', targetUser )> 0 
					then left( targetUser ,charindex('@', targetUser )-1)
				else  targetUser 
			end )
				like userAccount.item 
		)
		AND
		(
				CHARINDEX('<ALL>', @UserDomain )>0
				or @UserDomain = ''
				or @UserDomain  is null
				or
				targetDomain 
						  like userDomain.item 
			)
	)-- Filter Target User
	
)-- With
--select * from ACSData

select 
-- ALLRow

AgentMachine
	=CASE
		when  R.DR <= @hostview then
	   AgentMachine
	   ELSE
		case  when  CHARINDEX('.',  AgentMachine  )>0 then LEFT(AgentMachine,CHARINDEX('.',  AgentMachine  ) -1) + '@Foreshow.trial'
				 else AgentMachine  + '@Foreshow.trial'
		end
		 
	END
	,EventMachine  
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
	,TargetSID
	,TargetDomain
	,TargetUser
	,EventId
	,EventDesc 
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

GRANT EXECUTE ON dbo.[FS_ACS_Domain_Tracking] TO AdtServer
GO

