
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2010/1/15
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_Domain_Tracking', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_Domain_Tracking;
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
	,[string01] = '',[string02]='',[string03]='',[string04]='',[string05]='',[string06]='',[string07]='',[string13]='',[string19]='' 
	 FROM   AdtServer.dvHeader    (NOLOCK)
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
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select item from dbo.fn_DelimitedSplit8K(@AgentMachine,',')) 
					)
		AND 
			EventId IN 
			( 
			/*ClientDOmain, ClientUser, TargetDomain, TargetUser*/
			608,609
			,612
			,624,626,627,628,629
			,630,631,634,635,636,637,638,639
			,641,643,644
			/*PrimaryDomain, PrimaryUser*/
			,4722,4723,4724,4725,4726
			,4730,4731,4734,4735,4737
			,4754,4755,4758
			,4764,4765,4766,4767
			,4780,4781
			,4794
			,5376,5377
			)
	    AND (Right( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,1) <> '$') 
		)
	AND
	(
		(
			@user_SID <> '' and
			(
				 @user_SID = '[ALL]'  
				or LTRIM(RTRIM(@user_SID)) = ',' 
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
		)
	)
	AND
	(
		(
			@target_SID <> ''
			and( 
				 @target_SID = '[ALL]'  
				or LTRIM(RTRIM(@target_SID)) = ',' 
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
					targetDomain    like targetDomain.item 
				)
			)
		)
	)
	/*
UNION ALL

/*Get From DvAll5*/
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
	,[string01] ,[string02],[string03],[string04],[string05]
	,[string06]='',[string07]='',[string13]='',[string19]='' 
	 FROM   AdtServer.dvAll5   (NOLOCK)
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
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select item from dbo.fn_DelimitedSplit8K(@AgentMachine,',')) 
					)
		AND 
	EventId IN 
		(
		632,633 /*異動人員: string01; targetuser: Domain*/
		,660 /*異動人員: string01; targetuser: Domain*/
		,4662 /*物件型態: string01,物件名稱: string02,修改屬性: string03 */
		,4728,4729 /*異動人員: string01*/
		,4727 /*string02*/
		,4732,4733	/*異動人員: string01*/
		,4756,4757/*異動人員: string01*/
		
		)
	AND (Right( (case when len(eventid) =3 then ClientUser else PrimaryUser end) ,1) <> '$')
	)
		AND
	(
		(
			@user_SID <> '' and
			(
				 @user_SID = '[ALL]'  
				or LTRIM(RTRIM(@user_SID)) = ',' 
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
		)
	)
	AND
	(
		(
			@target_SID <> ''
			and( 
				 @target_SID = '[ALL]'  
				or LTRIM(RTRIM(@target_SID)) = ',' 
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
					case when eventid in (	632,633 /*異動人員: string01; targetuser: Domain*/
							,660 /*異動人員: string01; targetuser: Domain*/
							,4728,4729 /*異動人員: string01*/
							,4732,4733	/*異動人員: string01*/
							,4756,4757/*異動人員: string01*/
					) 
					then 
						string01 
					when eventid  in(4662 /*物件型態: string01,物件名稱: string02,修改屬性: string03 */,4727 )  
						then string02
					else
						case 
							when charindex('@',targetUser )> 0 
							then left( targetSID ,charindex('@',targetUser)-1)
							else targetUser
						end 
					end
						like targetUser.item 
					)
			)
			AND (
				@targetDomain <> '' and 
				(
					eventid in (	
							4662 /*物件型態: string01,物件名稱: string02,修改屬性: string03 */
							,4728,4729 /*異動人員: string01*/
							,4732,4733	/*異動人員: string01*/
							,4756,4757/*異動人員: string01*/
					)
					or 
					@targetDomain = '[ALL]' 
					or
					case when eventid in (632,633 /*異動人員: string01; targetuser: Domain*/
							,660 /*異動人員: string01; targetuser: Domain*/)
						then targetUser
							else
								targetDomain 
							end 
								   like targetDomain.item 
				)
			)
		)
	)
	 
UNION ALL
/*Get From DvAll5 帳號使用之登入登出紀錄*/
Select AgentMachine, EventMachine
	,CreationTime
	,[UserSID] =(case when len(eventid)=3 then HeaderSID else targetSID end) 
	,[UserDomain] = case when len(eventid)=3 then 
			case when HeaderDomain <> ClientDomain then HeaderDomain +';' + ClientDomain else HeaderDomain end 
			else  TargetDomain  End
	,[UserAccount] = case when len(eventid)=3 then 
			case when HeaderUser <> ClientUser then HeaderUser +';' + ClientUser else HeaderUser end 
		else  TargetUser   End
	,[TargetDomain] = case when len(eventid)=3 then [TargetDomain] else HeaderDomain End
	,[TargetUser]= case when len(eventid)=3 then [TargetUser] else HeaderUser End
	,EventId
	,EventDesc = dbo.FS_EVENTDESCRIPTION(EventId,[S/F])
	,[string01] ,[string02],[string03],[string04],[string05]
	,[string06]='',[string07]='',[string13]='',[string19]='' 
FROM             AdtServer.dvAll5   (NOLOCK)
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
		(CreationTime BETWEEN @StartDate AND @EndDate ) 
		AND eventid in (528,538,540,551,4624,4634,4647) 
		AND ( @AgentMachine is null or 
					@AgentMachine = '[ALL]' 
					or AgentMachine in (select item from dbo.fn_DelimitedSplit8K(@AgentMachine,',')) 
					)
		and (case when len(eventid)=3 then string01 else string02 end)<> '3' 
		and right( (case when len(eventid) = 3 then HeaderUser else targetUser end ),1) <>'$'
	)
	AND
	(
		(
			@user_SID <> '' and 
			(
				 @user_SID = '[ALL]'  
				or LTRIM(RTRIM(@user_SID)) = ',' 
				or
				case when eventid in (540) then clientSid
				else
				(case when len(eventid) =3 then headerSid  else targetSID end)
				end 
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
					(case when eventid in (540) then
					ClientUser
					else
					(case 
						when charindex('@',(case when len(eventid) =3 then HeaderUser else targetUser end) )> 0 
							then left((case when len(eventid) =3 then HeaderUser else targetUser end) ,charindex('@',(case when len(eventid) =3 then HeaderUser else targetUser end))-1)
						else (case when len(eventid) =3 then HeaderUser else targetUser end) 
					end )
					end)
						like userAccount.item 
				)
			)
			AND (
				@UserDomain <> '' and
				( 
					@UserDomain = '[ALL]' 
					or
					case when eventid in (540) then
					ClientDomain
					else
					(case when len(eventid) =3 then HeaderDomain else targetDomain end ) 
					end 
					  like userDomain.item 
				)
			)
		)
	)
UNION ALL
/*Get From DvAll5*/
Select AgentMachine, EventMachine
	,CreationTime
	,[UserSID] =(case when len(eventid)=3 then ClientSID else PrimarySID end) 
	,[UserDomain]= case
			 when len(eventid)=3 and eventid <>566 then HeaderDomain 
			when eventid = 566 then ClientDomain
			else  PrimaryDomain  End
	,[UserAccount] = case when len(eventid)=3 and eventid <>566  then HeaderUser  
			when eventid = 566 then ClientUser
			else   PrimaryUser   End
	,TargetSID
	,TargetDomain
	,TargetUser
	,EventId
	,[string01] ,[string02],[string03],[string04],[string05]
	,[string06]='',[string07]='',[string13]='',[string19]='' 
	 FROM   AdtServer.dvAll5
WHERE 
        (CreationTime BETWEEN @StartDate AND @EndDate) 
AND ( @AgentMachine is null or @AgentMachine = '[ALL]' or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',')) )

AND (
		EventId IN (
					562,560,563,564  /*物件名稱: string02, 存取物件程式: string04, 存取權限: string05 */
					,566 /*物件型態:string01, 物件名稱:string02, 修改屬性: string03*/
					,4656 /*物件名稱:string02, 存取權限: string05*/
					)
                    AND [S/F]='S' 
	   AND ( Right(PrimaryUser,1) <> '$') 
		AND ( Right(ClientUser,1) <> '$') 
		AND ( Right(TargetUser,1) <> '$') 
		AND ( Right(HeaderUser,1) <> '$') 
		AND
		(
			/*all the same with user search*/

			(
				@UserAccount is null or LTRIM(RTRIM(@UserAccount)) = ',' or @UserAccount = '' or
				ClientUser IN (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
				or HeaderUser in (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
				or PrimaryUser in (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
			)
			AND (
				@UserDomain is null or LTRIM(RTRIM(@UserDomain)) = ',' or @UserDomain = '' or
				ClientDomain IN (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
				or HeaderDomain in (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
				or PrimaryDomain in (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
			)

		)
		AND
		(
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
			OR
			(
				(
				@targetUser is null or @targetUser = '' or
				string02 like @targetUser
				)

			)

		)
	)

UNION ALL
/*get from dvAll*/
Select AgentMachine, EventMachine
	,CreationTime
		,[UserSID] =(case when len(eventid)=3 then ClientSID else PrimarySID end) 
	,[UserDomain] = case
			 when len(eventid)=3 then [ClientDomain] 
			else  PrimaryDomain  End
	,[UserAccount] = case
			 when len(eventid)=3 then [ClientUser] 
			else  PrimaryUser  End
		,TargetSID
	,TargetDomain
	,TargetUser
	,EventId
	,[string01] ,[string02],[string03],[string04],[string05]
	,[string06],[string07],[string13],[string19] 
	 FROM   AdtServer.dvAll
WHERE 
        (CreationTime BETWEEN @StartDate AND @EndDate) 
AND ( @AgentMachine is null or @AgentMachine = '[ALL]' or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',')) )
AND (
	EventId IN 
		(
			642 /*string13*/
		)
		AND
		(

			(
				@UserAccount is null or LTRIM(RTRIM(@UserAccount)) = ',' or @UserAccount = '' or
				ClientUser IN (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
			)
			AND (
				@UserDomain is null or LTRIM(RTRIM(@UserDomain)) = ',' or @UserDomain = '' or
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
	
	) 
UNION ALL
/*get from dvAll*/
Select AgentMachine, EventMachine
	,CreationTime
		,[UserSID] =(case when len(eventid)=3 then ClientSID else PrimarySID end) 
	,[UserDomain] = case
			 when len(eventid)=3 then [ClientDomain] 
			else  PrimaryDomain  End
	,[UserAccount] = case
			 when len(eventid)=3 then [ClientUser] 
			else  PrimaryUser  End
	,TargetSID
	,TargetDomain
	,TargetUser
	,EventId
	,[string01] ,[string02],[string03],[string04],[string05]
	,[string06],[string07],[string13],[string19] 
	 FROM   AdtServer.dvAll
WHERE 
        (CreationTime BETWEEN @StartDate AND @EndDate) 
AND ( @AgentMachine is null or @AgentMachine = '[ALL]' or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',')) )
AND (
	EventId IN 
		(
			4720 /*TargetUser, string05,string06,string07,string13,string19*/
			,4738 /*TargetUser, 最近的密碼設定:string03,使用者帳戶控制: string05,帳戶有效期:string13*/
		)

		AND
		(
			(
				@UserAccount is null or LTRIM(RTRIM(@UserAccount)) = ',' or @UserAccount = '' or
				PrimaryUser IN (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
			)
			AND (
				@UserDomain is null or LTRIM(RTRIM(@UserDomain)) = ',' or @UserDomain = '' or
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

	) 
	*/
order by creationtime


 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_Domain_Tracking] TO AdtServer
GO

