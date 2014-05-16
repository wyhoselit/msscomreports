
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
Exec FS_SRU_PerfDaily
		@StartDate = '2013/11/20',
		@EndDate = '2014/1/21',
		@UserGroup = '137',
		@Path ='[ALL]',
		@ObjectName =NULL ,
		@countername =NULL;
		
		
		select ObjectName,CounterName from @TempPerf
		where ObjectName like '%%' and CounterName like '%'
		group by ObjectName,CounterName
		