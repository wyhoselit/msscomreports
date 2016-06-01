
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
EXEC FS_VRU_GetGroupList

EXEC [dbo].[FS_VRU_ResourceUsageReport]
		@StartDate = '2016/4/1'
		,@EndDate = '2015/12/30'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
		,@UserGroup='368'
--		,@UserGroup='137'
--		,@UserGroup='4970'
--		,@UserGroup='4970,4972'
		,@Servers = '[ALL]'
		,@Aggregation = 'Daily'
	
	EXEC [dbo].[FS_VRU_ResourceUsageReport]
		@StartDate = '2016/4/1'
		,@EndDate = '2016/4/30'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
		,@UserGroup='368' 
		,@Servers = '[ALL]'
		,@Aggregation = 'Daily'
			
*/		

-- Date:		2014/3/13
-- =============================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_VRU_ResourceUsageReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_VRU_ResourceUsageReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_VRU_ResourceUsageReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@Servers nvarchar(max) = NULL,
	@FilterDisk nvarchar(200) = NULL,
	@PerfHours nchar(100) = NULL,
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

declare @ObjectFilter nchar(2000);
declare @CounterFilter nchar(2000);
select @ObjectFilter = N'VMGuest-cpu,VMGuest-disk,VMGuest-memory,VMGuest-net,VMHost-cpu,VMHost-memory,VMHost-net';
select @CounterFilter = N'cpuUsedPct,freeMB,memoryActivePct,usedStorageGB,usageRateKB/s'



 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError


if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_VRU_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_VRU_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_VRU_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End

--select * from @TempPerf;
/*
delete from @TempPerf where 
	(FullName not like '%Windows%'  
	)
delete from @TempPerf where 	 ObjectName like 'Processor%' and InstanceName != '_Total'
*/	
--select * from @TempPerf;
delete from @TempPerf where 	 ObjectName = 'VMGuest-disk' and CounterName = 'usedStorageGB' and InstanceName != '_Total'
delete from @TempPerf where ObjectName = 'VMGuest-disk' and CounterName='usageRateKB/s'
if not (@FilterDisk is null or @FilterDisk = '' or @FilterDisk = 'ALL')  
BEGIN
delete from @TempPerf where ObjectName='LogicalDisk'  
							and  InstanceName not in (select txt_value  from dbo.FS_VRU_ParseText2Table(@FilterDisk,',')) 
END

 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError


-- DEV

	
	
 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError
  
  
select 
TopHost as Server,
TopLevelHostManagedEntityRowId ,
OrderName = case 
		when ObjectName like '%cpu' then 'A'
		when ObjectName like '%memory' then 'B'
		when ObjectName like '%-disk' and CounterName='freeMB' then 'C'
		when ObjectName like '%-disk' and CounterName='usedStorageGB' then 'C'
		when ObjectName like '%net' then 'D'
		end,
ObjectName = case 
		when ObjectName like '%cpu' then 'CPU'
		when ObjectName like '%memory' then N'記憶體'
		when CounterName = 'usedStorageGB' then 'Storage'
		when CounterName = 'freeMB' then  N'磁碟 ' + InstanceName
		when ObjectName like '%net' then N'網卡 ' + InstanceName
		else ObjectName
		end ,
CounterName,
InstanceName,
sum(SampleCount) as SampleCount,
avg(AverageValue) as Value
from @TempPerf
group by TopHost,TopLevelHostManagedEntityRowId,
ObjectName,CounterName,InstanceName

Order by Server, OrderName
;

  

 
  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_VRU_ResourceUsageReport] TO OpsMgrReader
GO
