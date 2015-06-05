SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/3/25
/*

EXEC 	[dbo].[FS_SNPTC_DISKReport]
		@StartDate = '2015/5/29'
		,@EndDate = '2015/5/31'
		,@PreStartDate =  '2015/5/20'
		,@PreEndDate = '2015/5/28'
		,@UserGroup='187'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
		,@Servers = '[ALL]' --'ACS' ,
		,@Aggregation = 'Daily'
*/
-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SNPTC_DISKReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SNPTC_DISKReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SNPTC_DISKReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@PreStartDate datetime,
	@PreEndDate datetime = NULL,
	@PerfHours nchar(100) = NULL,
	@UserGroup nvarchar(max) = Null,
	@Servers nvarchar(max) = NULL,
	@FilterDisk nvarchar(200) =NULL,
	@Aggregation nchar(10) =NULL
WITH ENCRYPTION 
AS
BEGIN



/********SSRS Start***********/


set nocount on
	DECLARE @Error int
	DECLARE @ExecError int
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
Declare @PreTempPerf Table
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
[Disk TypeNumber] int,
[Disk Type] nvarchar(max),
[File System] nvarchar(10)  ,
PropertyXml xml
)
/*
insert into @LDInfo
exec FS_SNPTC_GetLDInfo @Path=@Servers
*/

declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter = N'Logical Disk'  ;
select @CounterFilter = N'Free Megabytes,% Free Space,% Used Space,Used Megabytes' ;


if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SNPTC_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
	
	insert into @PreTempPerf 
	exec   FS_SNPTC_PerfHourly  @PreStartDate, @PreEndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;


	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SNPTC_ParseText2Table(@PerfHours,',') )
	 delete from @PreTempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SNPTC_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SNPTC_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
	insert into @PreTempPerf 
		exec   FS_SNPTC_PerfDaily  @PreStartDate, @PreEndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End

if not (@FilterDisk is null or @FilterDisk = ''or @FilterDisk = 'ALL')  
BEGIN
delete from @TempPerf where ObjectName='Logical Disk'  
							and  InstanceName not in (select txt_value  from dbo.FS_SNPTC_ParseText2Table(@FilterDisk,',')) 
delete from @PreTempPerf where ObjectName='Logical Disk'  
							and  InstanceName not in (select txt_value  from dbo.FS_SNPTC_ParseText2Table(@FilterDisk,',')) 

END

 SET @Error = @@ERROR


select  Server, DisplayName,
	[DiskCapacityMB] = DiskUsageMB+HDDFreeMB
	,HDDFreeMB 
	,HDDUsage = ROUND( (100* DiskUsageMB/ (DiskUsageMB+HDDFreeMB) ),2)
	,HDDPrevUsage =ROUND( (100* [PreDiskUsageMB] / ([PreDiskUsageMB]+HDDFreeMB) ) , 2)
 FROM
(
  select 
	Server = D.TopHost
	, D.DisplayName 
	,[DiskUsageMB] = SUM( Case when D.CounterName = 'Used Megabytes' then D.AverageValue end )
	,HDDFreeMB = SUM(Case when D.CounterName = 'Free Megabytes' then D.AverageValue end)
	,[PreDiskUsageMB] =  SUM( Case when PD.CounterName = 'Used Megabytes' then PD.AverageValue end ) 
	,PreHDDFreeMB = SUM(Case when PD.CounterName = 'Free Megabytes' then PD.AverageValue end)
	FROM
		(
		select ROW_NUMBER() over
							(
							PARTITION BY TopLevelHostManagedEntityRowId, CounterName,InstanceName 
							ORDER BY Datetime DESC
							) as ROW
		 , *
		 from @TempPerf r
		) D
		Left Join
		(
			select ROW_NUMBER() over
							(
							PARTITION BY TopLevelHostManagedEntityRowId, CounterName,InstanceName 
							ORDER BY Datetime DESC
							) as ROW
			 , *
			 from @PreTempPerf r
		) PD on 
			PD.TopLevelHostManagedEntityRowId = D.TopLevelHostManagedEntityRowId
			AND PD.DisplayName = D.DisplayName
			AND PD.ROW = 1
	where D.ROW = 1
	Group by D.TopHost, D.DisplayName 
	
	) DISK
	order by Server,DisplayName asc


QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SNPTC_DISKReport] TO OpsMgrReader
GO




