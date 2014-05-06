 DECLARE @startdate as datetime 
 DECLARE @enddate as datetime 

--select @StartDate =DATEADD(day,-7,GETDATE()) , @EndDate = GETDATE()
select @startdate = '2013/5/20', @enddate = '2013/5/21'

Declare @UserGroup nchar(100)
Declare @PerfHours nchar(100)
Declare @SLAOnly  nchar(10)
Declare @Servers nchar(100)
Declare @DISKSLA int
Declare @CPUSLA int
Declare @MEMSLA int

select @PerfHours = '0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23'



-- SSRS
set nocount on
Declare @Aggregation nchar(10);
Declare @AggregationType nchar(10);

Declare @ThisAggregation nchar(10);
Declare @ObjectFilter nchar(100)
Declare @CounterFilter nchar(100)

select @ObjectFilter = N'Logical Disk' , @CounterFilter =N'% Used Space';

select @AggregationType = 'Hour', @Aggregation = 'Hourly' -- Hour,Day,Week,Month

select @ThisAggregation = @Aggregation;
if @ThisAggregation is null or @ThisAggregation = ''
Begin 
	select @ThisAggregation = 'Daily'
End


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


if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_PerfHourly_Unix  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_ParseText2Table_Unix(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_PerfDaily_UNIX  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End


select 
Path= TopHost
,AggregationType = case @AggregationType  
	when 'Month' then datepart(mm, datetime)
	when 'Day' then datepart(dd, datetime)
	when 'Week' then  datepart(DW,datetime)
	when 'Hour' then datepart(hh,datetime)
	else datepart(dd, datetime)
	end
, max(Objectname) as ObjectName
,  max(countername) as CounterName
,InstanceName
, max(Datetime)as Time
, Sum(SampleCount) as SampleCount
 ,  avg(averagevalue) as averagevalue
 , min(MinValue )as minValue 
, max(MaxValue)as maxValue
 from @TempPerf
where TopHost is not null 
Group by TopHost 
, case @AggregationType 
	when 'Month' then datepart(mm, datetime)	
	when 'Day' then datepart(dd, datetime)
	when 'Week' then  datepart(DW,datetime)
	when 'Hour' then datepart(hh,datetime)
	else datepart(dd, datetime)
	end
,InstanceName
order by AggregationType , TopHost


