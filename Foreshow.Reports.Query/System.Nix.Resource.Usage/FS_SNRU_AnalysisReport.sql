SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2015/6/10
/*
EXEC 	[dbo].[FS_SNRU_AnalysisReport]
		@StartDate = '2015/5/1'
		,@UserGroup = '187'
		,@EndDate = '2015/12/27'
		,@PerfHours = '8,9,10,11,12,13,14,15,16,17,18'
		,@Servers = '[ALL]'
		,@Aggregation = 'Daily'
		,@SLAOnly = N'False'
		,@DISKSLA = 90
		,@CPUSLA = 60
		,@MEMSLA = 60
		,@FilterDisk = '/,/home/sybase'
		,@MemObject ='Memory'
		,@MemCounter = '% Used Memory'
*/
-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SNRU_AnalysisReport')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SNRU_AnalysisReport] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SNRU_AnalysisReport
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@PerfHours nchar(100) = NULL,
	@Servers nvarchar(max) = NULL,
	@SLAOnly  nchar(10) ='false',
	@DISKSLA int = 95,
    @CPUSLA int =98,
    @MEMSLA int =95,
	@FilterDisk nchar(200) =NULL,
	@MemObject nchar(100) =NULL,
	@MemCounter nchar(100) =NULL,
	@Aggregation nchar(10) =NULL
WITH ENCRYPTION 
AS
BEGIN



/********SSRS Start***********/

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
	select @ThisMemObject = 'Memory'
End
else

select @ThisMemCounter = @MemCounter
if @ThisMemCounter is null or @ThisMemCounter  =''
Begin
	select @ThisMemCounter = '% Used Memory'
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
,InstanceName nvarchar(256)
,UsageMB Float
,FreePerAll float 
,FreeMBAll  float
)


declare @ObjectFilter nchar(200);
declare @CounterFilter nchar(200);
select @ObjectFilter = N'Processor,Logical Disk'  +','+ @ThisMemObject;
select @CounterFilter = N'% Processor Time,% Used Space' +',' + @ThisMemCounter;


if @ThisAggregation = 'Hourly'
Begin 
	insert into @TempPerf 
	exec   FS_SNRU_PerfHourly  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;

	if not (@PerfHours is null or @PerfHours = '')  
	BEGIN
	 delete from @TempPerf where datepart(hh,datetime) not in (select int_value from dbo.FS_SNRU_ParseText2Table(@PerfHours,',') )
	END
End
Else
Begin
 	insert into @TempPerf 
		exec   FS_SNRU_PerfDaily  @StartDate, @EndDate,@UserGroup,@Servers ,@ObjectFilter ,@CounterFilter;
End
if not (@FilterDisk is null or @FilterDisk = ''or @FilterDisk = 'ALL')  
BEGIN
delete from @TempPerf where ObjectName='Logical Disk'  
							and  InstanceName not in (select txt_value  from dbo.FS_SNRU_ParseText2Table(@FilterDisk,',')) 
END

delete from @TempPerf where (FullName like '%Windows%' )

;with Result  (Server, UserGroup, UserGroupID, HDDUsage,HDDUsageDetail, CPUUsage,MEMUsage)
AS

(select r.TopHost
,UserGroup = (Select '['+DisplayName +']' from vManagedEntity vME where (vME.FullName like 'Group_%' or vME.FullName like '%.Group' or  vME.ManagedEntityRowId IN (select int_value from dbo.FS_SNRU_ParseText2Table(@UserGroup,',') )) and vME.ManagedEntityRowId IN  (select SourceManagedEntityRowId FROM         vRelationship WHERE   TargetManagedEntityRowId = max(r.TopLevelHostManagedEntityRowID)  ) FOR XML PATH('') )
,UserGroupID = (Select cast(ManagedEntityRowId as nvarchar(20)) +'#'  from vManagedEntity vME where (vME.FullName like 'Group_%' or vME.FullName like '%.Group' or  vME.ManagedEntityRowId IN (select int_value from dbo.FS_SNRU_ParseText2Table(@UserGroup,',') )) and vME.ManagedEntityRowId IN  (select SourceManagedEntityRowId FROM         vRelationship WHERE   TargetManagedEntityRowId = max(r.TopLevelHostManagedEntityRowID)  ) FOR XML PATH('') )
,HDDUsagel= (
					select top 1 Disk.maxvalue  from 
					( select ROW_NUMBER() over
					(
					PARTITION BY TopLevelHostManagedEntityRowId, CounterName,InstanceName 
					ORDER BY Datetime DESC
					) as ROW
					, TopLevelHostManagedEntityRowId,InstanceName,Datetime
					,CounterName
					,AverageValue,MinValue,MaxValue
				from @TempPerf where
											TopHost= r.TopHost 
												and  ObjectName = 'Logical Disk'
					) Disk
					where Disk.ROW=1
					order by Disk.MaxValue desc
					)
,HDDUsageDetail= (
					select '['+Disk.InstanceName +': '+ cast ( Disk.maxvalue as nvarchar(5)) +'%]'  from 
					( select ROW_NUMBER() over
					(
					PARTITION BY TopLevelHostManagedEntityRowId, CounterName,InstanceName 
					ORDER BY Datetime DESC
					) as ROW
					, TopLevelHostManagedEntityRowId,InstanceName,Datetime
					,CounterName
					,AverageValue,MinValue,MaxValue
				from @TempPerf where
											TopHost= r.TopHost 
												and  ObjectName = 'Logical Disk'
					) Disk
					where Disk.ROW=1
					order by Disk.MaxValue desc
					FOR XML PATH('') 
					)
,CPUUsage= (select avg (AverageValue) from @TempPerf where TopHost= r.TopHost and ObjectName like 'Processor%')
,MEMUsage= (select avg (AverageValue) from @TempPerf where TopHost= r.TopHost and  ObjectName  in (select txt_value  from dbo.FS_SNRU_ParseText2Table(@ThisMemObject,','))  )

from @TempPerf r
Group By TopHost

)


select * from  Result 

where @SLAOnly = 'false' 
or (

@SLAOnly ='true' and 
	(
		( HDDUsage >= @DISKSLA)
		or (CPUUsage >= @CPUSLA)
		or (MEMUSage >= @MEMSLA )
	)

)

 SET @Error = @@ERROR

  
QuitError:
  RETURN @Error  

END
GO

GRANT EXECUTE ON dbo.[FS_SNRU_AnalysisReport] TO OpsMgrReader
GO


