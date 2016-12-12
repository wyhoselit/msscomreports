SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/3/25
/*

EXEC 	[dbo].[FS_SPTC_DISKReport]
		@StartDate = '2013/5/20',
		@EndDate = '2013/5/27',
		@PreStartDate =  '2013/5/12',
		@PreEndDate = '2013/5/19',
		@PerfHours = '8,9,10,11,12,13,14,15,16,17,18',
		@UserGroup='137', 
		@Servers = '[ALL]', --'ACS' , --
		@FilterDisk = 'ALL',
		@Aggregation = 'Daily'
*/
-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SPTC_DISKReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SPTC_DISKReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SPTC_DISKReport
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
[Disk Capacity B] float,
[Disk TypeNumber] int,
[Disk Type] nvarchar(max),
[File System] nvarchar(10)  ,
PropertyXml xml
)

insert into @LDInfo
exec FS_SPTC_GetLDInfo @Path=@Servers


declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter = N'LogicalDisk'  ;
select @CounterFilter = N'Free Megabytes,% Free Space' ;


if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SPTC_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
	
	insert into @PreTempPerf 
	exec   FS_SPTC_PerfHourly  @PreStartDate, @PreEndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;


	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SPTC_ParseText2Table(@PerfHours,',') )
	 delete from @PreTempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SPTC_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SPTC_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
	insert into @PreTempPerf 
		exec   FS_SPTC_PerfDaily  @PreStartDate, @PreEndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End

-- remove total
delete from @TempPerf where InstanceName = '_total'


if not (@FilterDisk is null or @FilterDisk = ''or @FilterDisk = 'ALL')  
BEGIN
delete from @TempPerf where ObjectName='LogicalDisk'  
							and  InstanceName not in (select txt_value  from dbo.FS_SPTC_ParseText2Table(@FilterDisk,',')) 
delete from @PreTempPerf where ObjectName='LogicalDisk'  
							and  InstanceName not in (select txt_value  from dbo.FS_SPTC_ParseText2Table(@FilterDisk,',')) 

END



 SET @Error = @@ERROR

  
;with Result  (Server,DisplayName, [DiskCapacityMB],HDDFreeMB, HDDUsage, HDDPrevUsage)
AS

(select r.TopHost
,InstanceName
,[DiskCapacityMB] = (select Top 1 [Disk Capacity B]/1024/1024 from @LDInfo where TopLevelHostManagedEntityRowId = r.TopLevelHostManagedEntityRowId and  [Disk Drive] = r.InstanceName) 
,HDDFreeMB= (select top 1 minvalue from @TempPerf 
							where TopHost= r.TopHost 
									and DisplayName = r.InstanceName 
									and CounterName ='Free Megabytes' 
									
									order by Datetime desc) 

,HDDUsage= (select top 1 ROUND(100 - minvalue , 4)  from @TempPerf 
						where TopHost= r.TopHost 
							and InstanceName = r.InstanceName 
							and CounterName ='% Free Space' 
							
							order by Datetime desc) 
,HDDPrevUsage= (select top 1 ROUND(100 - minvalue , 4) from @PreTempPerf 
						where 
							TopHost= r.TopHost 
							and InstanceName = r.InstanceName 
							and CounterName ='% Free Space' 
							
							order by Datetime desc) 
from @TempPerf r


Group By TopHost,TopLevelHostManagedEntityRowId,InstanceName

)


select *  from  Result 

order by Server,DisplayName asc


QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SPTC_DISKReport] TO OpsMgrReader
GO




