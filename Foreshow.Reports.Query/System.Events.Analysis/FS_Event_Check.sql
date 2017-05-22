
  
	Declare @TimeZoneOffset int
	SELECT @TimeZoneOffset = DATEDIFF(MINUTE,GetDate(),GetUTCDate());
	Declare @localZoneOffset int
	SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());
	
select EventID= MIN( EventId), firstCreation =  MIN(CreationTime),firstCollection = MIN(collectiontime) FROM [OperationsManagerAC].[AdtServer].[dvAll5] where EventId = '4776'
select EventID=MIN( EventNumber) , firstDatetime = MIN(Dateadd(minute,@localZoneOffset ,Datetime) ) from Event.vEvent ve where ve.EventNumber ='4776'

SELECT 
	LoginDate = CONVERT(CHAR(13),CreationTime,120)
   ,  *
  FROM [OperationsManagerAC].[AdtServer].[dvAll5]
  where EventId = '4776'
   and  CONVERT(CHAR(13),CreationTime,120) = '2017-05-15 10'
  order by CollectionTime
  
  		select
	LoginDate = CONVERT(CHAR(13),Dateadd(minute,@localZoneOffset ,Datetime) ,120) 
	,CreateTime = Dateadd(minute,@localZoneOffset ,Datetime)
	,* FROM
	Event.vEvent ve
	where ve.EventNumber ='4776'
	 And CONVERT(CHAR(13),Dateadd(minute,@localZoneOffset ,Datetime),120)  = '2017-05-15 10'  
	order by Datetime