SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2017/5/17
-- =============================================
select EventChannelRowId as Id, EventChannelTitle as Title from EventChannel

exec dbo.FS_SEA_EVENTS_AccountUsage 
		@StartDate = '2017/5/1'
		--,@EndDate = '2013/5/27'
		--,@FilterComp = '%'
*/
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SEA_EVENTS_AccountUsage')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SEA_EVENTS_AccountUsage] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SEA_EVENTS_AccountUsage
	@StartDate datetime
	, @EndDate datetime = NULL
	, @FilterComp  nvarchar(max) = '%'
	--,@UserGroup nvarchar(max) = Null
	--,@Path nvarchar(max) = NULL
	--,@EventIds nvarchar(max) = NULL
	--,@EventLevels nvarchar(max) = NULL
	--,@EventChannels nvarchar(max) = NULL
WITH ENCRYPTION 
AS
BEGIN


  DECLARE @maxview int
  DECLARE @hostview int
  Declare @limitdc int
  
  select @maxview = 20 , @hostview = 14, @limitdc = 1
  
	set nocount on
	

--set @startDate = GETDATE()-30
	  if @EndDate is null set @EndDate = GETDATE()

	Declare @TimeZoneOffset int
	SELECT @TimeZoneOffset = DATEDIFF(MINUTE,GetDate(),GetUTCDate());
	Declare @localZoneOffset int
	SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());

select
--ED.DR,
	Workstation = 
	CASE
		when  ED.DR <= @hostview then
	   ED.Workstation
	   ELSE
		case  when  CHARINDEX('.',  ED.Workstation  )>0 then LEFT(ED.Workstation,CHARINDEX('.',  ED.Workstation  ) -2) + '@FS.trial'
				 else Left(ED.Workstation,len(ED.Workstation)-1 )  + '@FS.trial'
		end
		
	END
	
		--, ED.Workstation
		,ED.TargetUserName 
		,ED.LoginDate
		,ED.Total
from
(

select  
		DR =  DENSE_RANK()  OVER 	(ORDER by  Workstation,TargetuserName  ) 
		,Workstation
		,TargetUserName
		,LoginDate
		,COUNT(*) as Total from 
(
select 
	Datetime = Dateadd(minute,@localZoneOffset ,Datetime)  
	,LoginDate = CAST(Dateadd(minute,@localZoneOffset ,Datetime)  AS DATE)  
	,Workstation=CONVERT(XML, REPLACE(CONVERT(NVARCHAR(MAX), ved.EventData), N' xmlns="http://schemas.microsoft.com/win/2004/08/events/event"',''))
		.value('(/EventData/DataItem/EventData/Data[@Name="Workstation"])[1]','nvarchar(max)')
	,TargetUserName = CONVERT(XML, REPLACE(CONVERT(NVARCHAR(MAX), ved.EventData), N' xmlns="http://schemas.microsoft.com/win/2004/08/events/event"',''))
		.value('(/EventData/DataItem/EventData/Data[@Name="TargetUserName"])[1]','nvarchar(max)')
	FROM
	Event.vEvent ve
   JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId 
	-- Cross Apply CONVERT(XML, REPLACE(CONVERT(NVARCHAR(MAX), ved.EventData), N' xmlns="http://schemas.microsoft.com/win/2004/08/events/event"','')).nodes('/EventData/DataItem/EventData') as T (c)
	where	 EventDisplayNumber = '4776' 
		 and
		(datetime >= @StartDate and datetime <= @EndDate)  
		and
		(
		--電腦嘗試驗證帳戶的認證。    驗證封裝: MICROSOFT_AUTHENTICATION_PACKAGE_V1_0  登入帳戶: duke  來源工作站: DUKE-NB  錯誤碼: 0x0  
			 RenderedDescription like N'%來源工作站__' + @FilterComp +'%'
			--may be in eng 
			or 
			 RenderedDescription like N'%Workstation__' + @FilterComp +'%'
			) 
			
) as vev
group by Workstation,TargetUserName,LoginDate 
  
  ) as ED
where ED.DR <= @maxview
order by  LoginDate,  Workstation, TargetUserName
  END
GO


GRANT EXECUTE ON dbo.FS_SEA_EVENTS_AccountUsage TO OpsMgrReader
GO

