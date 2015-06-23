
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
EXEC FS_SNRP_GetGroupList

EXEC [dbo].[FS_SNRP_Analysis_InventoryReport]
		@StartDate = '2015/5/29'
		,@EndDate = '2015/12/27'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
  		,@UserGroup= '187'
		,@Servers = '[ALL]'
		,@FilterDisk = 'ALL'
		,@MemObject ='Memory'
		,@MemCounter = '% Committed Bytes In Use,PercentMemoryUsed'
		,@Aggregation = 'Hourly'
		
*/		

-- Date:		2014/3/11
-- =============================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SNRP_Analysis_InventoryReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SNRP_Analysis_InventoryReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SNRP_Analysis_InventoryReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@Servers nvarchar(max) = NULL,
	@PerfHours nchar(100) = NULL,
	@FilterDisk nvarchar(200) = NULL,
	@MemObject nvarchar(100) = NULL,
	@MemCounter nvarchar(100) = NULL,
	@Aggregation nvarchar(10) = Daily
WITH ENCRYPTION 
AS
BEGIN
set nocount on
  DECLARE @Error int
  DECLARE @ExecError int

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
	select @ThisMemCounter = 'Available MBytes Memory,Used Memory MBytes'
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

Declare @TempDisk Table
(
TopLevelHostManagedEntityRowId int
,[DiskUsageMB] float
,HDDFreeMB float
,LastMinValue float
)  
declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter = N'Processor,Logical Disk'  +','+ @ThisMemObject;
select @CounterFilter = N'% Processor Time,% Free space,Used Megabytes,Free Megabytes' +',' + @ThisMemCounter;

 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SNRP_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SNRP_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SNRP_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End

delete from @TempPerf where (FullName like '%Windows%' ) ;


if not (@FilterDisk is null or @FilterDisk = '' or @FilterDisk = 'ALL')  
BEGIN
delete from @TempPerf where ObjectName='Logical Disk'  
							and  InstanceName not in (select txt_value  from dbo.FS_SNRP_ParseText2Table(@FilterDisk,',')) 
END

 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError

  
  Insert into @TempDisk

		select TopLevelHostManagedEntityRowId
				,[DiskUsageMB] = SUM( Case when Disk.CounterName = 'Used Megabytes' then Disk.AverageValue end )
				,HDDFreeMB = SUM(Case when Disk.CounterName = 'Free Megabytes' then Disk.AverageValue end)
				,LastMinValue = Min(case when Disk.CounterName='% Free space' then Disk.MinValue end)
		from
		 (
		select ROW_NUMBER() over 
			(
				PARTITION BY TopLevelHostManagedEntityRowId,CounterName,InstanceName 
				ORDER BY Datetime DESC
			) as ROW
			, TopLevelHostManagedEntityRowId,CounterName, InstanceName,Datetime
			,AverageValue, MinValue
		from @TempPerf where ObjectName = 'Logical Disk'
		) Disk
		where Disk.ROW =1
		Group by TopLevelHostManagedEntityRowId


 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError
  
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError


select 
	h.TopHost
	,[CPU_MIN] = avg(case when ObjectName like 'Processor%' THEN MinValue END)   
	,[CPU_MAX] = avg(case when ObjectName like 'Processor%' THEN MaxValue END)   
	,[CPU_AVG] = AVG(case when ObjectName like 'Processor%' THEN AverageValue END)   
	,[PhysicalMem] =Max( MemInfo.MUsed) + Max(MemInfo.MAvail)
	,[MEM_MIN] = avg(case when ObjectName = 'Memory' THEN MinValue END)   
	,[MEM_MAX] = avg(case when ObjectName = 'Memory'  THEN MaxValue END)   
	,[MEM_AVG] = AVG(case when ObjectName = 'Memory' THEN AverageValue END)   
	,[HDDSize] = Max(Disk.[DiskUsageMB]) +Max(Disk.HDDFreeMB)  
	,[DISK_MIN] = max(Disk.LastMinValue)  
from 
@TempPerf h
left join @TempDisk Disk on Disk.TopLevelHostManagedEntityRowId = h.TopLevelHostManagedEntityRowId
left join
	(select TopLevelHostManagedEntityRowId,  [MUsed] = 
			AVG( case  when CounterName= 'Used Memory MBytes'  then AverageValue end),
			[MAvail] =  AVG(  case  when CounterName = 'Available MBytes Memory'  then AverageValue end)
			from @TempPerf
			where CounterName= 'Used Memory MBytes' or CounterName= 'Available MBytes Memory' 
			 GROUP By TopLevelHostManagedEntityRowId) MemInfo
		on MemInfo.TopLevelHostManagedEntityRowId = h.TopLevelHostManagedEntityRowId
		
Group by h.TopHost
;

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SNRP_Analysis_InventoryReport] TO OpsMgrReader
GO

