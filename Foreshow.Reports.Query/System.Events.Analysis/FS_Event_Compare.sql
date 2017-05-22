select ACSLast= MAX(CreationTime) from  [OperationsManagerAC].[AdtServer].[dvAll5]   where EventId = '4776'
SELECT 
	LoginDate = CONVERT(CHAR(13),CreationTime,120)
     -- LoginDate = CAST(CreationTime  AS DATE)  
     --, Hour = DATEPART(HOUR,CreationTime)  
     , Total = COUNT(*) 
  FROM [OperationsManagerAC].[AdtServer].[dvAll5]
  where EventId = '4776' And CreationTime >= CAST(GETDATE()  AS DATE)   
    Group by  CONVERT(CHAR(13),CreationTime,120)
   --  CAST(CreationTime  AS DATE), DATEPART(HOUR,CreationTime) 
   order by
  LoginDate 
  --   Hour


	Declare @TimeZoneOffset int
	SELECT @TimeZoneOffset = DATEDIFF(MINUTE,GetDate(),GetUTCDate());
	Declare @localZoneOffset int
	SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());
	
	select 
	EventLast = max(Dateadd(minute,@localZoneOffset ,Datetime)) FROM
	Event.vEvent ve
	where ve.EventNumber ='4776'

	select
	LoginDate = CONVERT(CHAR(13),Dateadd(minute,@localZoneOffset ,Datetime) ,120) 
	 --LoginDate = CAST(Dateadd(minute,@localZoneOffset ,Datetime)  AS DATE)  
	 --,Hour = DATEPART(HOUR,Dateadd(minute,@localZoneOffset ,Datetime)) 
	,Total = COUNT(*)  FROM
	Event.vEvent ve
	where ve.EventNumber ='4776' And Dateadd(minute,@localZoneOffset ,Datetime) >= CAST(GETDATE()  AS DATE)   
	GROUP by CONVERT(CHAR(13),Dateadd(minute,@localZoneOffset ,Datetime) ,120)
	--CAST(Dateadd(minute,@localZoneOffset ,Datetime)  AS DATE)  ,DATEPART(HOUR,Dateadd(minute,@localZoneOffset ,Datetime)) 
	order by 
	LoginDate
	--Hour

SELECT CONVERT(CHAR(13),GETDATE(),120)

