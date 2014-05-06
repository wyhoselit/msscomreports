SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/3/6
/*
EXEC 	[dbo].[FS_SRU_MonthlyReport]
		@StartDate = '2013/5/1',
		@EndDate = '2013/5/30',
		@PerfHours = '8,9,10,11,12,13,14,15,16,17,18',
		@UserGroup='137', 
		@Servers = '[ALL]',
		@FilterDisk = 'ALL',
		@MemObject ='Memory,Paging File',
		@MemCounter = '% Committed Bytes In Use,PercentMemoryUsed',
		@Aggregation = 'Daily'
*/
-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SRU_MonthlyReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SRU_MonthlyReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SRU_MonthlyReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@PerfHours nchar(100) = NULL,
	@Servers nvarchar(max) = NULL,
	@FilterDisk nchar(200) =NULL,
	@MemObject nchar(100) =NULL,
	@MemCounter nchar(100) =NULL,
	@Aggregation nchar(10) ='Daily'
WITH ENCRYPTION 
AS
BEGIN




set nocount on
Declare @AggregationType nchar(10);

select @AggregationType = 'Day' -- Hour,Day,Week,Month


Declare @ThisMemObject nchar(100);
Declare @ThisMemCounter nchar(100);
Declare @ThisAggregation nchar(10);

select @ThisAggregation = @Aggregation;
if @ThisAggregation is null or @ThisAggregation = ''
Begin 
	select @ThisAggregation = 'Daily'
End

select @ThisMemObject = @MemObject
if @ThisMemObject is null or @ThisMemObject  =''
Begin
	select @ThisMemObject = 'memory'
End
else

select @ThisMemCounter = @MemCounter
if @ThisMemCounter is null or @ThisMemCounter  =''
Begin
	select @ThisMemCounter = 'PercentMemoryUsed,% Committed Bytes In Use'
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

declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);

select @ObjectFilter = N'Processor Information,Processor,LogicalDisk'  +','+ @ThisMemObject;
select @CounterFilter = N'% Processor Time,% Free Space' +',' + @ThisMemCounter;


--select @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SRU_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SRU_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SRU_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End


delete from @TempPerf where (FullName not like '%Windows%' ) ;

if not (@FilterDisk is null or @FilterDisk = '' or @FilterDisk = 'ALL')  
BEGIN
delete from @TempPerf where ObjectName='LogicalDisk'  
   and  InstanceName not in (select txt_value  from dbo.FS_SRU_ParseText2Table(@FilterDisk,',')) 
END

select 
Path= TopHost
,AggregationType = case @AggregationType  
	when 'Month' then datepart(mm, datetime)
	when 'Day' then datepart(dd, datetime)
	when 'Week' then  datepart(DW,datetime)
	when 'Hour' then datepart(hh,datetime)
	else datepart(dd, datetime)
	end
,ObjectName = 'CPU' 
, CounterName 
,max(instancename) as instancename
, max(Datetime)as Time
, Sum(SampleCount) as SampleCount
 , avg( averagevalue) as averagevalue
 , avg(MinValue )as minValue 
, avg(MaxValue)as maxvalue
 from @TempPerf
where TopHost is not null 
AND ( 
(ObjectName like 'Processor%' and instanceName = '_Total')
)
Group by TopHost
, case @AggregationType 
	when 'Month' then datepart(mm, datetime)	
	when 'Day' then datepart(dd, datetime)
	when 'Week' then  datepart(DW,datetime)
	when 'Hour' then datepart(hh,datetime)
	else datepart(dd, datetime)
	end
	
,Objectname,countername 
--add memory
UNION ALL
select 
Path= TopHost
,AggregationType = case @AggregationType  
	when 'Month' then datepart(mm, datetime)
	when 'Day' then datepart(dd, datetime)
	when 'Week' then  datepart(DW,datetime)
	when 'Hour' then datepart(hh,datetime)
	else datepart(dd, datetime)
	end
,ObjectName = 'Memory'
, CounterName = '% Memory Used' 
,max(instancename) as instancename
, max(Datetime)as Time
, Sum(SampleCount) as SampleCount
 , avg( averagevalue) as averagevalue
 , avg(MinValue )as minValue 
, avg(MaxValue)as maxvalue
 from @TempPerf
where TopHost is not null 
AND ( 
 ObjectName  in (select txt_value  from dbo.FS_SRU_ParseText2Table(@ThisMemObject,','))  
)
Group by TopHost
, case @AggregationType 
	when 'Month' then datepart(mm, datetime)
	when 'Day' then datepart(dd, datetime)
	when 'Week' then  datepart(DW,datetime)
	when 'Hour' then datepart(hh,datetime)
	else datepart(dd, datetime)
	end
,Objectname,countername 
UNION ALL
select 
Path= TopHost
,AggregationType = case @AggregationType  
	when 'Month' then datepart(mm, datetime)
	when 'Day' then datepart(dd, datetime)
	when 'Week' then  datepart(DW,datetime)
	when 'Hour' then datepart(hh,datetime)
	else datepart(dd, datetime)
	end
,ObjectName  ='DISK' 
, CounterName  = ' % Used Space'
,max(instancename) as instancename
, max(Datetime)as Time
, Sum(SampleCount) as SampleCount
 , 100 - avg( averagevalue) as averagevalue
 , 100 - max(MaxValue )as minValue 
, 100 - min(MinValue)as maxvalue
 from @TempPerf
where TopHost is not null 
AND ( 
 ObjectName = 'LogicalDisk'
)
Group by TopHost
, case @AggregationType 
	when 'Month' then datepart(mm, datetime)	
	when 'Day' then datepart(dd, datetime)
	when 'Week' then  datepart(DW,datetime)
	when 'Hour' then datepart(hh,datetime)
	else datepart(dd, datetime)
	end
	
,Objectname,countername 

order by AggregationType,TopHost

END
GO

GRANT EXECUTE ON dbo.[FS_SRU_MonthlyReport] TO OpsMgrReader
GO

