select FullName, *   FROM     Perf.vPerfHourly as vPerf    WITH(NOLOCK)
		INNER JOIN  
					   vPerformanceRuleInstance WITH(NOLOCK)  ON vPerformanceRuleInstance.PerformanceRuleInstanceRowId =  vPerf.PerformanceRuleInstanceRowId   
		 INNER JOIN  
					   vManagedEntity vME WITH(NOLOCK)  ON vPerf.ManagedEntityRowId = vME.ManagedEntityRowId  
		where FullName not like '%SystemCenter%'
		and FullName not like '%.Windows%'
		and FullName not like '%.SQLSer%'
		and FullName not like '%.NetworkManagement%'
		and FullName not like '%.Exchange%'
		and FullName not like '%veeam%'
		

Declare @TempPerf Table
(
   TopHost nvarchar(max)
,ManagedEntityRowId int
,ManagedEntityTypeRowId int
,TopLevelHostManagedEntityRowId int
,FullName nvarchar(max)
,Path nvarchar(max)
,Name  nvarchar(max)
,DisplayName nvarchar(max)
,ManagedEntityDefaultName nvarchar(max)
,RuleRowId int
,RuleSystemName nvarchar(256)
,RuleDefaultName nvarchar(256)
,RuleDefaultDescription nvarchar(max)
,ObjectName nvarchar(256)
,CounterName nvarchar(256)
,MultiInstanceInd bit
,LastReceivedDateTime Datetime
,InstanceName nvarchar(256)
,Datetime DateTime
,SampleCount int
,AverageValue float
,MinValue float
,MaxValue float
,StandardDeviation float

)
insert into @TempPerf 
	exec   FS_SNRP_PerfDaily 
		@startDate = '2015/1/1'
		,@UserGroup = '187'
		
		
				select  ObjectName,CounterName from @TempPerf
		Group By ObjectName,CounterName
		
		
		select  ObjectName,CounterName,InstanceName from @TempPerf
		Group By ObjectName,CounterName,InstanceName
		
		select FullName from @TempPerf  Group By FullName
		