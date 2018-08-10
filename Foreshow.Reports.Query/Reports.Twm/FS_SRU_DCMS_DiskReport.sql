SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2018/7/5
/*
declare @from datetime
set @from  = dateadd(m,-1,getdate()) 
EXEC 	[dbo].[FS_SRU_DCMS_DiskReport]
		@SLAOnly ='false'
		,@StartDate = @from  -- '2018/1/1'
		,@EndDate = '2016/12/25'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
		,@UserGroup='137'
		,@Servers = '[ALL]'
		,@SLAOnly ='False'
		,@Aggregation = 'Hourly'
*/
-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SRU_DCMS_DiskReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SRU_DCMS_DiskReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SRU_DCMS_DiskReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@PerfHours nchar(100) = NULL,
	@Servers nvarchar(max) = NULL,
	@SLAOnly varchar(10) = 'True',
	@DISKSLA int = 95,
	@Aggregation nchar(10) ='Hourly'
WITH ENCRYPTION 
AS
BEGIN



set nocount on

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

Declare @LDInfo TABLE
(
TopLevelHostManagedEntityRowId int,
 Path nvarchar(max),
 Server nvarchar(max),
 [Disk Drive] nvarchar(max),
[Disk Capacity MB] float,
[Disk Capacity B] float,
[Disk TypeNumber] int,
[Disk Type] nvarchar(max),
[File System] nvarchar(10)  ,
PropertyXml xml
)


declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter =N'LogicalDisk';
select @CounterFilter = N'Free Megabytes';

if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SRU_DCMS_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SRU_DCMS_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SRU_DCMS_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End
delete @TempPerf where InstanceName = '_Total'

--select * from @TempPerf

insert into @LDInfo
exec FS_SRU_DCMS_GetLDInfo

--select * from @LDInfo

;with Result  (Server,DisplayName, [DiskCapacityMB],HDDFreeMB)
AS

(select r.TopHost
,DisplayName
,[DiskCapacityMB] = (select Top 1 [Disk Capacity B]/1024/1024 from @LDInfo where TopLevelHostManagedEntityRowId = r.TopLevelHostManagedEntityRowId and  [Disk Drive] = r.DisplayName) 
,HDDFreeMB= (select top 1 minvalue from @TempPerf where TopLevelHostManagedEntityRowId = r.TopLevelHostManagedEntityRowId and DisplayName = r.DisplayName and CounterName ='Free Megabytes' order by Datetime desc) 
from @TempPerf r
where datepart(hh,datetime) in (select int_value from dbo.FS_SRU_DCMS_ParseText2Table(@PerfHours,',') )

Group By TopLevelHostManagedEntityRowId, TopHost,DisplayName

)

select *, (HDDFreeMB*100 /  [DiskCapacityMB]) as DiskPerFree, Admin = dbo.FS_Twm_Dcms_Admin(Server, default, default)   from  Result 

where @SLAOnly = 'false' 
or (

@SLAOnly ='true' and 
	(
		( 100 - (HDDFreeMB*100 /  [DiskCapacityMB])  >= @DISKSLA)
	)

)


END
GO

GRANT EXECUTE ON dbo.[FS_SRU_DCMS_DiskReport] TO OpsMgrReader
GO

