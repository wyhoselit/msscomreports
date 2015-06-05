
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
EXEC FS_SNRP_GetGroupList

EXEC [dbo].[FS_SNRP_Analysis_InventoryReport]
		@StartDate = '2013/5/20'
		,@EndDate = '2013/5/27'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
--		,@UserGroup= '137'
		,@UserGroup= '4887'
--		,@UserGroup= '313,1144'
		,@Servers = '[ALL]'
		,@FilterDisk = 'ALL'
		,@MemObject ='Memory,Paging File'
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
	select @ThisMemCounter = 'Available MBytes'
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
,LastMinValue float
)
Declare  @Inventory TABLE 
  ( 
	TopLevelHostManagedEntityRowId int
    ,PhysicalMemory float 
    ,LogicalDisk  nvarchar(max) 
    ,HDDSize float 
  )	 
  
declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter = N'Processor Information,Processor,LogicalDisk'  +','+ @ThisMemObject;
select @CounterFilter = N'% Processor Time,% Free space' +',' + @ThisMemCounter;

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
				, Min(MinValue) 
		from
		 (
		select ROW_NUMBER() over 
			(
				PARTITION BY TopLevelHostManagedEntityRowId,InstanceName 
				ORDER BY Datetime DESC
			) as ROW
			, TopLevelHostManagedEntityRowId,InstanceName,Datetime
			,AverageValue,MinValue,MaxValue
		from @TempPerf where ObjectName = 'Logical Disk'
		) Disk
		where Disk.ROW =1
		Group by TopLevelHostManagedEntityRowId

 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError
  
  /*
  select * FROM         vManagedEntity e2 
	 left join vManagedEntityProperty p2 on p2.managedentityrowid = e2.ManagedEntityRowId  
	 WHERE  todatetime is null 
	 and toplevelHostmanagedEntityRowId = 3424
  */
	insert into @Inventory
	 select  TopLevelHostManagedEntityRowId
	 ,PhysicalMemory = max(Convert(float,PhysicalMemory)) 
	 ,LogicalDisk = 
	STUFF( ( 
	 SELECT      
			   ','+ e2.DisplayName+ CAST(CAST( T2.PropertyXML.value('.','decimal')/1024/1024/1024 AS DECIMAL(38,0)) AS VARCHAR(10) )   + ' G' 
	 FROM         vManagedEntity e2 
	 left join vManagedEntityProperty p2 on p2.managedentityrowid = e2.ManagedEntityRowId  
	 CROSS APPLY p2.PropertyXml.nodes('/Root/Property') AS T2(PropertyXML) 
	 WHERE  todatetime is null and e2.TopLevelHostManagedEntityRowId = temp2.TopLevelHostManagedEntityRowId and   (Fullname LIKE '%LogicalDisk%') 
	 and T2.PropertyXML.value('@Guid','uniqueidentifier')IN ('60C0B971-D523-6564-0BE5-E8649E194A25') 
	 and T2.PropertyXML.value('.','nvarchar(256)') is not null
	 and  e2.DisplayName LIKE '[A-Z]%'
	 order by e2.DisplayName
	 FOR XML PATH('')  
	 ) ,1,1,'')
	   ,HDSize = sum(Convert(float,LogicalDisk)) 
	  FROM 
	 ( 
	 SELECT      
	    TopLevelHostManagedEntityRowId
	 ,          [PhysicalMemory] = CASE 
			   WHEN (T.PropertyXML.value('@Guid','uniqueidentifier') = 'D2012547-6EEF-FFCF-EF83-316AEFF4F079') THEN 
			   T.PropertyXML.value('.','nvarchar(256)') END 
	 ,          [LogicalDisk] = CASE 
			   WHEN (T.PropertyXML.value('@Guid','uniqueidentifier') = '60C0B971-D523-6564-0BE5-E8649E194A25') THEN 
			   T.PropertyXML.value('.','nvarchar(256)') END 
	 FROM         vManagedEntity e 
	 left join vManagedEntityProperty p on p.managedentityrowid = e.ManagedEntityRowId  
	 CROSS APPLY p.PropertyXml.nodes('/Root/Property') AS T(PropertyXML) 
	 WHERE  todatetime is null and   (FullName LIKE 'Microsoft.Windows.OperatingSystem:%' or FullName LIKE 'microsoft.windows.%logicaldisk%' ) 
	 and T.PropertyXML.value('@Guid','uniqueidentifier')IN (
	 'D2012547-6EEF-FFCF-EF83-316AEFF4F079' 
	 ,'60C0B971-D523-6564-0BE5-E8649E194A25') 
	 ) temp2  where 1 =1 

	 group by TopLevelHostManagedEntityRowId ;

 SET @Error = @@ERROR
  IF @Error <> 0 GOTO QuitError


select 
	h.TopHost
	,[CPU_MIN] = avg(case when ObjectName like 'Processor%' THEN MinValue END)   
	,[CPU_MAX] = avg(case when ObjectName like 'Processor%' THEN MaxValue END)   
	,[CPU_AVG] = AVG(case when ObjectName like 'Processor%' THEN AverageValue END)   
	,[PhysicalMem] = max(Inventory.PhysicalMemory)  
	,[MEM_MIN] = avg(case when ObjectName = 'Memory' THEN MinValue END)   
	,[MEM_MAX] = avg(case when ObjectName = 'Memory'  THEN MaxValue END)   
	,[MEM_AVG] = AVG(case when ObjectName = 'Memory' THEN AverageValue END)   
	,[HDDInfo] = MAX(Inventory.LogicalDisk)
	,[HDDSize] = max(Inventory.HDDSize)  
	,[DISK_MIN] = max(Disk.LastMinValue)  
from 
@TempPerf h
left join @TempDisk Disk on Disk.TopLevelHostManagedEntityRowId = h.TopLevelHostManagedEntityRowId
left join @Inventory Inventory on Inventory.TopLevelHostManagedEntityRowId = h.TopLevelHostManagedEntityRowId
Group by h.TopHost
;

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SNRP_Analysis_InventoryReport] TO OpsMgrReader
GO

