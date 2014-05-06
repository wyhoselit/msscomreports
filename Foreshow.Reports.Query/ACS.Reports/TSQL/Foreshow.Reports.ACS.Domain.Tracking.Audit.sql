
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
	@UserDomain nvarchar(max) = Null,
	@UserAccount nvarchar(max) = NULL,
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
	,[UserDomain] = case when LEN(EventID) =3 then ClientDomain Else PrimaryDomain end
	,[UserAccount] = case when LEN(EventID)=3 then ClientUser Else PrimaryUser end
	,TargetDomain
	,TargetUser
	,EventId
	,[string01] = '',[string02]='',[string03]='',[string04]='',[string05]='',[string06]='',[string07]='',[string13]='',[string19]='' 
	 FROM   AdtServer.dvHeader
WHERE 
        (CreationTime BETWEEN @StartDate AND @EndDate) 
AND ( @AgentMachine is null or @AgentMachine = '[ALL]' or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',')) )
AND (
	EventId IN 
			( 
			/*ClientDOmain, ClientUser, TargetDomain, TargetUser*/
			608,609
			,612
			,624,626,627,628,629
			,630,631,634,635,636,637,638,639
			,641,643,644
			)
	   AND  (Right(PrimaryUser,1) <> '$') 
		AND ( Right(ClientUser,1) <> '$') 
		AND ( Right(TargetUser,1) <> '$') 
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
UNION

Select AgentMachine, EventMachine
	,CreationTime
	,[UserDomain] = case when LEN(EventID) =3 then ClientDomain Else PrimaryDomain end
	,[UserAccount] = case when LEN(EventID)=3 then ClientUser Else PrimaryUser end
	,TargetDomain
	,TargetUser
	,EventId
	,[string01] = '',[string02]='',[string03]='',[string04]='',[string05]='',[string06]='',[string07]='',[string13]='',[string19]='' 
	 FROM   AdtServer.dvHeader
WHERE 
        (CreationTime BETWEEN @StartDate AND @EndDate) 
AND ( @AgentMachine is null or @AgentMachine = '[ALL]' or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',')) )
AND (
	EventId IN 
			( 
			/*PrimaryDomain, PrimaryUser*/
			4722,4723,4724,4725,4726
			,4730,4731,4734,4735,4737
			,4754,4755,4758
			,4764,4765,4766,4767
			,4780,4781
			,4794
			,5376,5377
			)
	   AND	(Right(PrimaryUser,1) <> '$') 
		AND ( Right(ClientUser,1) <> '$') 
		AND ( Right(TargetUser,1) <> '$') 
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
UNION
/*Get From DvAll5*/
Select AgentMachine, EventMachine
	,CreationTime
	,[UserDomain] = case when LEN(EventID) =3 then ClientDomain Else PrimaryDomain end
	,[UserAccount] = case when LEN(EventID)=3 then ClientUser Else PrimaryUser end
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
	EventId IN 
		(
		632,633 /*異動人員: string01; targetuser: Domain*/
		,660 /*異動人員: string01; targetuser: Domain*/
		)
	   AND (Right(PrimaryUser,1) <> '$') 
		AND ( Right(ClientUser,1) <> '$') 
		AND ( Right(TargetUser,1) <> '$') 
		AND
		(
		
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
					@targetUser is null or @targetUser = '' or
					string01 like @targetUser
				)
			
			)
		)
	) 

UNION
Select AgentMachine, EventMachine
	,CreationTime
	,[UserDomain] = case when LEN(EventID) =3 then ClientDomain Else PrimaryDomain end
	,[UserAccount] = case when LEN(EventID)=3 then ClientUser Else PrimaryUser end
	,TargetDomain
	,TargetUser
	,EventId
	,[string01] ,[string02],[string03],[string04],[string05]
	,[string06]='',[string07]='',[string13]='',[string19]='' 
	 FROM   AdtServer.dvAll5
WHERE 
        (CreationTime BETWEEN @StartDate AND @EndDate) 
AND ( @AgentMachine is null or @AgentMachine = '[ALL]' or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',')) )
AND
    (
		EventId IN 
		(
		4662 /*物件型態: string01,物件名稱: string02,修改屬性: string03 */
		,4728,4729 /*異動人員: string01*/
		,4727 /*string02*/
		,4732,4733	/*異動人員: string01*/
		,4756,4757/*異動人員: string01*/
		)
	   AND (Right(PrimaryUser,1) <> '$') 
		AND ( Right(ClientUser,1) <> '$') 
		AND ( Right(TargetUser,1) <> '$') 
	AND
		(
		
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
					@targetUser is null or @targetUser = '' or
					string01 like @targetUser
				)
			
			)
		)
	) 

UNION
/*Get From DvAll5 帳號使用之登入登出紀錄*/
Select AgentMachine, EventMachine
	,CreationTime
	,[UserDomain] = case when len(eventid)=3 then 
			case when HeaderDomain <> ClientDomain then HeaderDomain +';' + ClientDomain else HeaderDomain end 
			else  TargetDomain  End
	,[UserAccount] = case when len(eventid)=3 then 
			case when HeaderUser <> ClientUser then HeaderUser +';' + ClientUser else HeaderUser end 
		else  TargetUser   End
	,[TargetDomain] = case when len(eventid)=3 then [TargetDomain] else HeaderDomain End
	,[TargetUser]= case when len(eventid)=3 then [TargetUser] else HeaderUser End
	,EventId
	,[string01] ,[string02],[string03],[string04],[string05]
	,[string06]='',[string07]='',[string13]='',[string19]='' 
	 FROM   AdtServer.dvAll5
WHERE 
        (CreationTime BETWEEN @StartDate AND @EndDate) 
AND ( @AgentMachine is null or @AgentMachine = '[ALL]' or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',')) )

AND (
		Eventid in
				(
					528
					,538
					,540
					,551
				) 
			and right(targetUser,1) <> '$' 
			and right(HeaderUser,1) <>'$'
			and right(PrimaryUser,1) <> '$'
			and right(ClientUser,1) <> '$'
		and  string01 <> '3'
		AND
		(
		/*540 
			Header : IUSR_FSSQL2005	LABSQL2008	
			Primary: IUSR_FSSQL2005	LABSQL2008	
			ClientUser: Administrator	FSLAB
			*/
			(
				(
					@UserAccount is null or LTRIM(RTRIM(@UserAccount)) = ',' or @UserAccount = '' or
					(
						ClientUser IN (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
					OR	HeaderUser In (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
					OR PrimaryUser in (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
					)
				)
				AND (
					@UserDomain is null or LTRIM(RTRIM(@UserDomain)) = ',' or @UserDomain = '' or
					(
						ClientDomain IN (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
					OR	HeaderDomain IN (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
					OR PrimaryDomain IN (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
					)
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
					@targetUser is null or @targetUser = '' or
					string01 like @targetUser
				)
			
			)
		)
	)

UNION
Select AgentMachine, EventMachine
	,CreationTime
	,[UserDomain] = case when len(eventid)=3 then 
			case when HeaderDomain <> ClientDomain then HeaderDomain +';' + ClientDomain else HeaderDomain end 
			else  TargetDomain  End
	,[UserAccount] = case when len(eventid)=3 then 
			case when HeaderUser <> ClientUser then HeaderUser +';' + ClientUser else HeaderUser end 
		else  TargetUser   End
	,[TargetDomain] = case when len(eventid)=3 then [TargetDomain] else HeaderDomain End
	,[TargetUser]= case when len(eventid)=3 then [TargetUser] else HeaderUser End
	,EventId
	,[string01] ,[string02],[string03],[string04],[string05]
	,[string06]='',[string07]='',[string13]='',[string19]='' 
	 FROM   AdtServer.dvAll5
WHERE 
        (CreationTime BETWEEN @StartDate AND @EndDate) 
AND ( @AgentMachine is null or @AgentMachine = '[ALL]' or AgentMachine in (select txt_value from dbo.fn_ParseText2Table(@AgentMachine,',')) )

AND (
		Eventid in
				(
					4624
					,4634
					,4647
				) 
			and 	right(targetUser,1) <> '$' 
			and right(HeaderUser,1) <>'$'
			and right(PrimaryUser,1) <> '$'
			and right(ClientUser,1) <> '$'
			and string02 <> '3'
		AND
		(
		
			(
				(
					@UserAccount is null or LTRIM(RTRIM(@UserAccount)) = ',' or @UserAccount = '' or
					targetUser IN (select txt_value from dbo.fn_ParseText2Table(@UserAccount,','))
				)
				AND (
					@UserDomain is null or LTRIM(RTRIM(@UserDomain)) = ',' or @UserDomain = '' or
					targetDomain IN (select txt_value from dbo.fn_ParseText2Table(@UserDomain,','))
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
					@targetUser is null or @targetUser = '' or
					string01 like @targetUser
				)
			
			)
		)

	)

UNION
/*Get From DvAll5*/
Select AgentMachine, EventMachine
	,CreationTime
	,[UserDomain]= case
			 when len(eventid)=3 and eventid <>566 then HeaderDomain 
			when eventid = 566 then ClientDomain
			else  PrimaryDomain  End
	,[UserAccount] = case when len(eventid)=3 and eventid <>566  then HeaderUser  
			when eventid = 566 then ClientUser
			else   PrimaryUser   End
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

UNION
/*get from dvAll*/
Select AgentMachine, EventMachine
	,CreationTime
	,[UserDomain] = case
			 when len(eventid)=3 then [ClientDomain] 
			else  PrimaryDomain  End
	,[UserAccount] = case
			 when len(eventid)=3 then [ClientUser] 
			else  PrimaryUser  End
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
UNION
/*get from dvAll*/
Select AgentMachine, EventMachine
	,CreationTime
	,[UserDomain] = case
			 when len(eventid)=3 then [ClientDomain] 
			else  PrimaryDomain  End
	,[UserAccount] = case
			 when len(eventid)=3 then [ClientUser] 
			else  PrimaryUser  End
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
order by creationtime


 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_Domain_Tracking] TO AdtServer
GO

