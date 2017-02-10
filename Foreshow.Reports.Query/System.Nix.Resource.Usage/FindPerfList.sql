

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
	exec   FS_SNRU_PerfHourly
		@startDate = '2012/1/1'
		,@UserGroup = '187'
		--,@UserGroup='251'
		
				select  ObjectName,CounterName from @TempPerf
		Group By ObjectName,CounterName
		
		
		select  ObjectName,CounterName,InstanceName from @TempPerf
		Group By ObjectName,CounterName,InstanceName
		
		select * from @TempPerf where FullName like '%v89%'
		