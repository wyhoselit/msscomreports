 DECLARE @startdate as datetime 
 DECLARE @enddate as datetime 


Declare @UserGroup nchar(100)
Declare @PerfHours nchar(100)
Declare @SLAOnly  nchar(10)
Declare @Servers nchar(100)

select @StartDate = DATEADD(dd,-14, GETDATE()) ,
 @SLAOnly = 'false',
 @PerfHours = '0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23',
  @UserGroup='137',
  @Servers = 'ALL'





set nocount on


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
exec   FS_PerfDaily_Analysis  @StartDate, @EndDate,@UserGroup,@Servers , N'Processor Information,Processor,memory,LogicalDisk,System' ,N'% Processor Time,Processor Queue Length,Available MBytes,Pages/Sec,% Free Space,Avg. Disk sec/Read,Avg. Disk sec/Write';
select * from @TempPerf;

delete from @TempPerf 
where (FullName not like '%Windows%' )  


select 
TopHost as Server,
TopLevelHostManagedEntityRowId ,
ObjectName = case ObjectName when 'Processor Information' then 'Processor' when 'System' then 'Processor' else ObjectName end,
CounterName,
InstanceName,
sum(SampleCount) as SampleCount,
avg(AverageValue) as AverageValue,
avg(MinValue) as MinValue,
avg(MaxValue) as MaxValue
 from @TempPerf
group by TopHost,TopLevelHostManagedEntityRowId,ObjectName,CounterName,InstanceName
 ;

