declare @startDate datetime
declare @endDate datetime


select Total = COUNT(*)
	,DFrom = MIN(CAST(Dateadd(HOUR,8 ,Datetime) AS DATE))
	,DTo = Max(CAST(Dateadd(HOUR,8 ,Datetime) AS DATE))  from Event.vEvent 
select Total_4776 = COUNT(*)
	,DFrom = MIN(CAST(Dateadd(HOUR,8 ,Datetime) AS DATE))
	,DTo = Max(CAST(Dateadd(HOUR,8 ,Datetime) AS DATE))   from Event.vEvent  where EventDisplayNumber = '4776'
	
set @startDate = GETDATE()-30
	  if @EndDate is null set @EndDate = GETDATE()

	Declare @TimeZoneOffset int
	SELECT @TimeZoneOffset = DATEDIFF(MINUTE,GetDate(),GetUTCDate());
	Declare @localZoneOffset int
	SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());
	
	select * from  
	 Event.vEvent ve 
	 JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId 
		where ve.EventOriginId in (
				--get only different by day
					select   MAX(EventOriginId)
					   from Event.vEvent ve 
					  where EventDisplayNumber = '4776' 
					 and
					(datetime >= @StartDate and datetime <= @EndDate)  
					and LoggingComputerRowId in (select top 2 LoggingComputerRowId from Event.vEvent where EventDisplayNumber='4776' Group by LoggingComputerRowId order by LoggingComputerRowId)
					Group by  CAST(Dateadd(minute,@localZoneOffset ,Datetime) AS DATE),ParameterHash
		)
		
	 /*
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
	*/
	
	--get only different by day
	select   MAX(EventOriginId)
		,CAST(Dateadd(minute,@localZoneOffset ,Datetime) AS DATE)
		,ParameterHash
	   from Event.vEvent ve 
	  where EventDisplayNumber = '4776' 
	Group by  CAST(Dateadd(minute,@localZoneOffset ,Datetime) AS DATE),ParameterHash
	
	
	
	select row= ROW_NUMBER() 
            OVER(
			 PARTITION BY  CAST(Dateadd(minute,@localZoneOffset ,Datetime) AS DATE)
									
			  ORDER by Datetime) 
         , RenderedDescription ,ParameterHash
           , *
          from Event.vEvent ve
		JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId    
		where EventNumber = 4776
		
		
		
		
		
	/*
	
	
		select 
			LoginDate = CAST(Dateadd(minute,@localZoneOffset ,Datetime)  AS DATE) 
			,RenderedDescription
			--,EventDataXml = CONVERT(XML, REPLACE(CONVERT(NVARCHAR(MAX), max(ved.EventData) ), N' xmlns="http://schemas.microsoft.com/win/2004/08/events/event"',''))
		 from Event.vEvent ve
		JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId 
		Cross Apply ved.EventData.nodes('/EventData/DataItem/EventData') as T(C)
	where ve.EventNumber ='4776'
	--and RenderedDescription not like '%RD-%'
	and
	(datetime >= @StartDate and datetime <= @EndDate) 
	Group by  CAST(Dateadd(minute,@localZoneOffset ,Datetime)  AS DATE),RenderedDescription
	
	
	select top 1000  * from Event.vEvent ve
		JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId 
	where ve.EventNumber ='4776'
	--and RenderedDescription not like '%RD-%'
	and
	(datetime >= @StartDate and datetime <= @EndDate) 

	
select * from 
(
select top 100
	ve.DateTime
	,Workstation=CONVERT(XML, REPLACE(CONVERT(NVARCHAR(MAX), ved.EventData), N' xmlns="http://schemas.microsoft.com/win/2004/08/events/event"',''))
		.value('(/EventData/DataItem/EventData/Data[@Name="Workstation"])[1]','nvarchar(max)')
	,TargetUserName = CONVERT(XML, REPLACE(CONVERT(NVARCHAR(MAX), ved.EventData), N' xmlns="http://schemas.microsoft.com/win/2004/08/events/event"',''))
		.value('(/EventData/DataItem/EventData/Data[@Name="TargetUserName"])[1]','nvarchar(max)')
	FROM
	Event.vEvent ve
   JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId 
	where ve.EventNumber ='4776'
	and
	(datetime >= @StartDate and datetime <= @EndDate) 

) as ve


--http://stackoverflow.com/questions/17332257/query-xml-while-ignoring-namespace

select top 100
	ve.DateTime
	,ve.EventDisplayNumber
	,T2Value = T2.c.value('(/*:EventData/*:Data[@Name="TargetUserName"])[1]','nvarchar(max)')
	,TValue = T.c.value('(/*:EventData/Data[@Name="TargetUserName"])[1]','nvarchar(max)')
	
	,TValue = T.c.value('(/*:EventData)[1]','nvarchar(max)')
	--https://blog.sqlauthority.com/2009/02/13/sql-server-simple-example-of-reading-xml-file-using-t-sql/
	,TValue = ved.EventData.value('(/*:EventData/*:DataItem/*:EventData/Data[1])[1]','nvarchar(max)')
	,XMLTFragment = T.c.query('.')
	,XMLT1Fragment = T1.c.query('.')
	,XMLT2Fragment = T2.c.query('.')
	FROM
	Event.vEvent ve
   JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId 
	CROSS APPLY ved.EventData.nodes('/*:EventData/*:DataItem') AS T(C)
	 cross apply T.C.nodes('*:EventData') as T1(C)
	 cross apply T1.C.nodes('*:Data') as T2(C)
	where ve.EventNumber ='4776'
	and
	(datetime >= @StartDate and datetime <= @EndDate) 

select ve.EventDisplayNumber,ve.DateTime,ved.RenderedDescription,ved.EventData
		FROM
	Event.vEvent ve
   JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId 
  where ve.EventDisplayNumber=4776  


--https://www.simple-talk.com/sql/database-administration/manipulating-xml-data-in-sql-server/
-- using value() method only
;WITH XMLNAMESPACES ('http://schemas.microsoft.com/win/2004/08/events/event' AS ns)
select top 100
	ve.DateTime
	,ve.EventDisplayNumber
	,Value = c.value('(/ns:EventData)[1]','nvarchar(max)')
	,XMLFragment = c.query('.')
	FROM
	Event.vEvent ve
   JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId 
	CROSS APPLY ved.EventData.nodes('/EventData/DataItem/ns:EventData') AS T(C)
		
	where ve.EventNumber ='4776'
	and
	(datetime >= @StartDate and datetime <= @EndDate) 
	
	


--https://www.simple-talk.com/sql/database-administration/manipulating-xml-data-in-sql-server/
-- using value() method only
;WITH XMLNAMESPACES ('http://schemas.microsoft.com/win/2004/08/events/event' AS ns)
--;WITH XMLNAMESPACES(DEFAULT 'http://schemas.microsoft.com/win/2004/08/events/event') -- return empty
--;WITH XMLNAMESPACES(DEFAULT '') -- WITH XMLNAMESPACES 子句中不允許空的 URI。
--//*[name()='EventData']/*[name=()='Data' and @Name='TargetUserName']
--https://www.sevecek.com/EnglishPages/Lists/Posts/Post.aspx?ID=76
--EventData/DataItem/*[name()='EventData']/*[name=()='Data' and @Name='TargetUserName']
--;WITH XMLNAMESPACES(DEFAULT 'http://schemas.microsoft.com/win/2004/08/events/event')
select top 100
	ve.DateTime
	,ve.EventDisplayNumber
	--http://www.jasonstrate.com/2010/11/xquery-for-the-non-expert-value/
	,XMLFragment = d.query('.')
	, TargetUserName= d.value('(.)[1]','nvarchar(max)')
	--,Test = ved.EventData.value('EventData/DataItem/*[name()="EventData"]/*[name=()="Data" and @Name="TargetUserName"]','nvarchar(max)')
	,Testbn =ved.EventData.query('/EventData/DataItem/child::node()').value('(EventData/Data/@Name)[1]','nvarchar(max)') --MICROSOFT_AUTHENTICATION_PACKAGE_V1_0scomadminTECH-SCOM0x0
	,QueryNode =ved.EventData.query('/EventData/DataItem/child::node()')
	/*
		<EventData xmlns="http://schemas.microsoft.com/win/2004/08/events/event">
	  <Data Name="PackageName">MICROSOFT_AUTHENTICATION_PACKAGE_V1_0</Data>
	  <Data Name="TargetUserName">HealthMailbox542d7a3f2c324a2a8afbf940c285b9a5@FSTECH.Foreshow</Data>
	  <Data Name="Workstation">TECH-ADEX</Data>
	  <Data Name="Status">0x0</Data>
	</EventData>
	*/
	,ved.EventData.value('(./EventData/DataItem/Data[@Name="Workstation"])[1]', 'nvarchar(max)')
	,EventDataData1=ved.EventData.value('(/EventData/DataItem/EventData[1]/Data)[1]', 'nvarchar(max)')
	,EventDataDataItem1=ved.EventData.value('(/EventData/DataItem)[1]', 'nvarchar(max)')
	,EventData1=ved.EventData.value('(/EventData)[1]', 'nvarchar(max)')
	,ved.EventData
	,TestAllDot =ved.EventData.query('/EventData/DataItem/child::node()/*').value('(.)[1]','nvarchar(max)') --MICROSOFT_AUTHENTICATION_PACKAGE_V1_0scomadminTECH-SCOM0x0
	,QueryNodeAll =ved.EventData.query('/EventData/DataItem/child::node()/*')
	/*
	<p1:Data xmlns:p1="http://schemas.microsoft.com/win/2004/08/events/event" Name="PackageName">MICROSOFT_AUTHENTICATION_PACKAGE_V1_0</p1:Data>
<p2:Data xmlns:p2="http://schemas.microsoft.com/win/2004/08/events/event" Name="TargetUserName">HealthMailbox542d7a3f2c324a2a8afbf940c285b9a5@FSTECH.Foreshow</p2:Data>
<p3:Data xmlns:p3="http://schemas.microsoft.com/win/2004/08/events/event" Name="Workstation">TECH-ADEX</p3:Data>
<p4:Data xmlns:p4="http://schemas.microsoft.com/win/2004/08/events/event" Name="Status">0x0</p4:Data>
*/
--	,E.D.value('.','nvarchar(max)')
	FROM
	Event.vEvent ve
   JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId 
	CROSS APPLY ved.EventData.nodes('/EventData/DataItem/node()') as E(D) 
		
	where ve.EventNumber ='4776'
	and
	(datetime >= @StartDate and datetime <= @EndDate) 
