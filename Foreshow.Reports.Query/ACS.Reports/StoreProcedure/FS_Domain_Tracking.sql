
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2010/5/19
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_Domain_Tracking', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_Domain_Tracking;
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
-- GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_Domain_Tracking')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.FS_Domain_Tracking AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_Domain_Tracking
	@StartDate datetime,
	@EndDate datetime = NULL,
	@AgentMachine nvarchar(max) = Null,
	@user_SID nvarchar(max) = Null,
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
	@target_SID nvarchar(max) = NULL,
	@targetDomain nvarchar(max) = NULL,
	@targetUser nvarchar(max) = NULL,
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

 if @target_SID is null set @target_SID = ''
 if @targetUser is null set @targetUser = ''
 if @targetDomain is null set @targetDomain = ''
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
		
WITH ACSData AS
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
		,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F]) 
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
		APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@target_SID,',') include_targetsid
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@targetUser,',') targetUser
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@targetDomain,',') targetDomain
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
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
					)
	-- AND (
	--			Right( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,1) <> '$'
	--			) 
	) -- Filter Event
	AND
		(
			(
				@user_SID <> '' and
				(
					 @user_SID = '[ALL]'  
					or
					case when len(eventid) =3 then ClientSid  else PrimarySID end like include_usersid.item 
				)	-- userSID not '' and userSID
			) -- userSID
			OR 
				(
					(
						@UserAccount <> '' and
						(
							@UserAccount = '[ALL]' 
							or
							case 
								when charindex('@', ( case when len(eventid) =3 then ClientUser else PrimaryUser end)  )> 0
								 then left( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,charindex('@',( case when len(eventid) =3 then ClientUser else PrimaryUser end))-1)
								else ( case when len(eventid) =3 then ClientUser else PrimaryUser end) 
							end 
								like userAccount.item 
						)
					) -- User Account not '' and Account
					AND 
						(
							@UserDomain <> '' and
							(
								@UserDomain = '[ALL]' 
								or
								( case when len(eventid) =3 then ClientDomain else PrimaryDomain end)    like userDomain.item 
							) -- User Domain
						) -- UserDomain not '' and User Domain
				) --User : SID or (Account & Domain)
		) -- and USER
	AND
		(
			(
				@target_SID <> ''
				and( 
					 @target_SID = '[ALL]'  
					or
					targetSID like include_targetsid.item 
				) 
			) -- target SID
			OR 
			(
				(
					@targetUser <> '' 
					AND
						(
							@targetUser = '[ALL]' 
							or
								case 
									when charindex('@',targetUser )> 0 
									then left( targetSID ,charindex('@',targetUser)-1)
									else targetUser
								end 
							like targetUser.item 
						)
				) -- target User
				AND 
					(
						@targetDomain <> '' and 
						(
							@targetDomain = '[ALL]' 
							or
								targetDomain 
								   like targetDomain.item 
						)
					) -- target Domain
			) -- target SID or (Target USer and Domain)
		) -- and Target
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
		,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F]) 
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
		APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@target_SID,',') include_targetsid
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@targetUser,',') targetUser
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@targetDomain,',') targetDomain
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
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
					)
	 --  AND ( Right( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,1) <> '$') 
	) -- Filter Event Id
	AND
		(
			(
				@user_SID <> '' and
				(
					 @user_SID = '[ALL]'  
					or
					case when len(eventid) =3 then ClientSid  else PrimarySID end like include_usersid.item 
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
							when charindex('@', ( case when len(eventid) =3 then ClientUser else PrimaryUser end)  )> 0
							 then left( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,charindex('@',( case when len(eventid) =3 then ClientUser else PrimaryUser end))-1)
							else ( case when len(eventid) =3 then ClientUser else PrimaryUser end) 
						end 
							like userAccount.item 
					)
				) -- Account
				AND (
						@UserDomain <> '' and
						(
							@UserDomain = '[ALL]' 
							or
							( case when len(eventid) =3 then ClientDomain else PrimaryDomain end)    like userDomain.item 
						)
					) -- Domain
			) -- (User and DOmain)
		)-- User SID or (User and DOmain)
		AND
			(
			
				(
					@targetUser <> '' and
					(
						@targetUser = '[ALL]' 
						or
						case when eventid in (	4727,4737) then string02
						else string01
						end
						like targetUser.item 
					) -- not '' and ( string 01/02 like targetUser)
				) -- string 01/02  
				OR
				(
					(
						@target_SID <> ''
						and( 
							 @target_SID = '[ALL]'  
							or
							targetSID like include_targetsid.item 
						)
					) -- target SID
					OR 
					(
						(
							@targetUser <> '' 
							and
								(
									@targetUser = '[ALL]' 
									or
										case 
											when charindex('@',targetUser )> 0 
											then left( targetUser ,charindex('@',targetUser)-1)
											else targetUser
										end 
										like targetUser.item 
								) 
						) -- target User
						AND
							(
								@targetDomain <> '' and 
								(
									@targetDomain = '[ALL]' 
									or
										targetDomain 
										   like targetDomain.item 
								)
							) -- target Domain
					)  -- target SID OR (User and Domain)
				) -- string01/02 OR target 
			)	 --target 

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
		,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F]) 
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
		APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@target_SID,',') include_targetsid
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@targetUser,',') targetUser
		CROSS
		APPLY dbo.fn_DelimitedSplit8K(@targetDomain,',') targetDomain
	WHERE
	(        
		(CreationTime BETWEEN @StartDate AND @EndDate) 
		AND EventId IN (560,562,563,564,566,4662,4656)
		AND ( @AgentMachine is null or 
			@AgentMachine = '[ALL]' 
			or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
			) -- Agent AND
		AND [S/F]='S' 
	--	AND (Right( (case when len(eventid)=3 then HeaderUser else PrimaryUser end)    ,1) <> '$') 
	) -- WHERE
	AND
		(
			(
				@user_SID <> ''
				 and (
					@user_SID = '[ALL]'  
					or
					 headerSid  like include_usersid.item 
				)-- SID and 
			) --SID
			OR 
			(
				(
					 @UserAccount <> '' and
					( 
						@UserAccount = '[ALL]' 
						or
						case 
							when charindex('@',  HeaderUser) > 0 then left(  HeaderUser ,charindex('@', HeaderUser)-1)
							else  HeaderUser 
						end 
							like userAccount.item 
					) -- User Account and
				) -- User Account
				AND 
				(
					@UserDomain <> '' and
					(
						@UserDomain = '[ALL]' 
						or
						 HeaderDomain   like userDomain.item 
					) -- Userdomain and
				)-- UserDomain AND User Account
			) -- User SID OR (UserDomain and UserAccount)
		) -- USER ACCOUNT		
		AND
			(
				
				(
					@targetUser <> '' and
					(
						@targetUser = '[ALL]' 
						or
						string02		/*物件名稱*/
						like targetUser.item 
					) -- targetUser '' and
				) -- targetUser string02 OR
				OR
				(
					(
						@target_SID <> ''
						and
						( 
							@target_SID = '[ALL]'  
							or
							targetSID like include_targetsid.item 
						) -- target SID and
					) -- target SID
					OR 
					(
						(
							@targetUser <> '' and
							(
								@targetUser = '[ALL]' 
								or
									case 
										when charindex('@',targetUser )> 0 
										then left( targetUser ,charindex('@',targetUser)-1)
										else targetUser
									end
									like targetUser.item 
							) -- targetUser
						)
						AND (
							@targetDomain <> '' and 
							(
								@targetDomain = '[ALL]' 
								or
								targetDomain 
								   like targetDomain.item 
							) -- target Domain
						) --AND targetUser AND TargetDomain
					) -- TargetSID OR (targetUser AND TargetDomain)
				)	-- string02 OR TargetUSER
			) -- USERAccount and TargetUSER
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
		,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F]) 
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
	APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@target_SID,',') include_targetsid
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@targetUser,',') targetUser
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@targetDomain,',') targetDomain
	WHERE         
	(
		(CreationTime BETWEEN @StartDate AND @EndDate) 
		AND 
			EventId IN (
					642 /*		string03 & vbCrLf &string05  & vbCrLf &string13*/
					,4720		/*string03 & vbCrLf & string05 & string07 & vbCrLf & string13 & vbCrLf & string19 & vbCrLf*/
					,4738 /*最近的密碼設定: & string03 & vbCrLf & 使用者帳戶控制: & string05 & vbCrLf &帳戶有效期: & string13 */
					)
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
					)
	--   AND (Right( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,1) <> '$') 
	) -- EVENT ID
	AND
		(
			(
				@user_SID <> '' and
				(
					 @user_SID = '[ALL]'  
					or
					case when len(eventid) =3 then ClientSid  else PrimarySID end like include_usersid.item 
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
							when charindex('@', ( case when len(eventid) =3 then ClientUser else PrimaryUser end)  )> 0
							 then left( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,charindex('@',( case when len(eventid) =3 then ClientUser else PrimaryUser end))-1)
							else ( case when len(eventid) =3 then ClientUser else PrimaryUser end) 
						end 
							like userAccount.item 
					)
				)
				AND (
					@UserDomain <> '' and
					(
						@UserDomain = '[ALL]' 
						or
						( case when len(eventid) =3 then ClientDomain else PrimaryDomain end)    like userDomain.item 
					)
				)
			) -- USER SID or (Account and Domain)
		) -- User
		AND
			(
				(
					@target_SID <> ''
					and( 
						 @target_SID = '[ALL]'  
						or
						targetSID like include_targetsid.item 
					)
				)
				OR 
				(
					(
						@targetUser <> '' and
						(
							@targetUser = '[ALL]' 
							or
								case 
									when charindex('@',targetUser )> 0 
									then left( targetSID ,charindex('@',targetUser)-1)
									else targetUser
								end 
								like targetUser.item 
							)
					)
					AND (
						@targetDomain <> '' and 
						(
							@targetDomain = '[ALL]' 
							or
								targetDomain 
								   like targetDomain.item 
						)
					)
				) -- target SID or (User And Domain)
			) -- target
			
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
		,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F]) 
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
	APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
	WHERE 
	(        
		(CreationTime BETWEEN @StartDate AND @EndDate ) 
		AND eventid in (528,538,551) 
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
					)
		and  string01 <> '3' 
	--	and right(  HeaderUser,1) <>'$'
	) -- Event
	AND
		(
			(
				@user_SID <> '' and 
				(
					 @user_SID = '[ALL]'  
					or LTRIM(RTRIM(@user_SID)) = ',' 
					or headerSid 
					 like include_usersid.item 
				)
			) -- User SID
			OR 
			(
				(
					@UserAccount <> '' and 
					(
						@UserAccount = '[ALL]' 
						or
						case 
							when charindex('@', HeaderUser )> 0 
								then left( HeaderUser ,charindex('@', HeaderUser)-1)
							else HeaderUser  
						end
							like userAccount.item 
					)
				) -- Account
				AND
					(
						@UserDomain <> '' and
						( 
							@UserDomain = '[ALL]' 
							 or HeaderDomain
							  like userDomain.item 
						)
					) -- Domain
			) -- User SID or (Account and Domain)
		) -- User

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
		,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F]) 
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
	APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
	WHERE 
	(        
		(CreationTime BETWEEN @StartDate AND @EndDate ) 
		AND eventid in (540) 
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
					)
		and string01 <> '3' 
	--	and right(ClientUser,1) <>'$'
	) -- Event
	AND
		(
			(
				@user_SID <> '' and 
				(
					 @user_SID = '[ALL]'  
					or LTRIM(RTRIM(@user_SID)) = ',' 
					or
					 clientSid
					 like include_usersid.item 
				)
			)
			OR 
			(
				(
					@UserAccount <> '' and 
					(
						@UserAccount = '[ALL]' 
						or
						(case 
							when charindex('@',ClientUser)> 0 
								then left(ClientUser,charindex('@',ClientUser)-1)
							else ClientUser
						end )
								like userAccount.item 
					)
				) -- Account
				AND 
					(
						@UserDomain <> '' and
						( 
							@UserDomain = '[ALL]' 
							or
							ClientDomain
							  like userDomain.item 
						)
					) -- Domain
			) -- User SID OR (Account and Domain)
		) -- User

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
		,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F]) 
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
	APPLY dbo.fn_DelimitedSplit8K(@user_SID,',') include_usersid
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserAccount,',') userAccount
	CROSS
	APPLY dbo.fn_DelimitedSplit8K(@UserDomain,',') userDomain
	WHERE 
	(        
		(CreationTime BETWEEN @StartDate AND @EndDate ) 
		AND eventid in (4624,4634,4647) 
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',') ) 
					)
		and string02 <> '3' 
	--	and right( targetUser,1) <>'$'
	) -- Event
	AND
		(
			(
				@user_SID <> '' and 
				(
					 @user_SID = '[ALL]'  
					or LTRIM(RTRIM(@user_SID)) = ',' 
					or
					 targetSID 
					 like include_usersid.item 
				)
			)
			OR 
			(
				(
					@UserAccount <> '' and 
					(
						@UserAccount = '[ALL]' 
						or

						(case 
							when charindex('@', targetUser )> 0 
								then left( targetUser ,charindex('@', targetUser )-1)
							else  targetUser 
						end )
							like userAccount.item 
					)
				) -- Account
				AND (
					@UserDomain <> '' and
					( 
						@UserDomain = '[ALL]' 
						or
						targetDomain 
						  like userDomain.item 
					)
				) -- Domain
			) -- User SID OR (Account and Domain)
		) -- User
) -- With
--select * from ACSData

select 
-- ALLRow
[EventMachineTotal]
,[Total]
,[RowNumber]
, AgentMachine, EventMachine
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
	,[string19] From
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

GRANT EXECUTE ON dbo.[FS_Domain_Tracking] TO AdtServer
GO

