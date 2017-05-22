select MAX(CreationTime) from  [OperationsManagerAC].[AdtServer].[dvAll5]   where EventId = '4776'



	Declare @TimeZoneOffset int
	SELECT @TimeZoneOffset = DATEDIFF(MINUTE,GetDate(),GetUTCDate());
	Declare @localZoneOffset int
	SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());
	
	
	
SELECT 
      Workstation =[String02]
      ,TargetUserName = [TargetUser]
      , LoginDate = CAST(CreationTime  AS DATE)  
     , Total = COUNT(*) 
     , TotalDate = COUNT(DISTINCT  CAST(CreationTime  AS DATE)  )
  FROM [OperationsManagerAC].[AdtServer].[dvAll5]
  where EventId = '4776'
    Group by  CAST(CreationTime  AS DATE)  ,TargetUser, String02
   
  order by    LoginDate, Workstation, TargetUserName