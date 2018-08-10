SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2016/5/25
-- =============================================
select EventChannelRowId as Id, EventChannelTitle as Title from EventChannel

exec dbo.FS_SEA_DCMS_EVENTS 
		@StartDate = '2016/5/10'
		--,@EndDate = '2013/5/27'
		--,@UserGroup='137'
		--,@Path = '[ALL]'
		--,@EventIds = ''
		,@EventChannel = '3,4' ;
*/
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SEA_DCMS_EVENTS')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SEA_DCMS_EVENTS] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SEA_DCMS_EVENTS
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@Path nvarchar(max) = NULL,
	@EventIds nvarchar(max) = NULL,
	@EventLevels nvarchar(max) = NULL,
	@EventChannels nvarchar(max) = NULL
WITH ENCRYPTION 
AS
BEGIN


	set nocount on
	  DECLARE @Error int
	  DECLARE @ExecError int
	  if @EndDate is null set @EndDate = GETDATE()

	Declare @TimeZoneOffset int
	SELECT @TimeZoneOffset = DATEDIFF(MINUTE,GetDate(),GetUTCDate());
	Declare @localZoneOffset int
	SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());
	 SET @Error = @@ERROR
	 IF @Error <> 0 GOTO QuitError



	 SELECT  
		TopHost = (select ''+Name from vmanagedEntity TLH where TLH.managedEntityRowID = vME.TopLevelHostManagedEntityRowID  FOR XML PATH('')  )  
		,EventDisplayNumber
		,EventLevelId 
		,EventChannelTitle
		,Datetime = Dateadd(minute,@localZoneOffset ,Datetime)  
		,ved.RenderedDescription as [EventDescription]
	FROM
	(
	select 
	*
	, RN =  ROW_NUMBER() Over (Partition by EventDisplayNumber, EventLevelID, EventChannelRowId, LoggingComputerRowID, DateTime Order by DateTime )
	
	FROM
	Event.vEvent ve
		 where 
	(datetime >= @StartDate and datetime <= @EndDate) 
	and 
	 (@EventLevels is NULL OR
		 @EventLevels = '-1' OR
		 @EventLevels = 'ALL' OR
		 @EventLevels = '' OR
		(
		EventLevelID IN  ( 
		select int_value FROM   dbo.FS_SEA_DCMS_ParseText2Table(@EventLevels,',')  )    
		)
		)
	and 
	 (@EventChannels is NULL OR
		 @EventChannels = '-1' OR
		 @EventChannels = '' OR
		(
		EventChannelRowId IN  ( 
		select int_value FROM   dbo.FS_SEA_DCMS_ParseText2Table(@EventChannels,',')  )    
		)
		)
	 and 
	 (@EventIds is NULL OR
		 @EventIds = '-1' OR
		 @EventIds = '' OR
		(
		EventDisplayNumber IN  ( 
		select int_value FROM   dbo.FS_SEA_DCMS_ParseText2Table(@EventIds,',')  )    
		)
		)
	) as ve
	
		LEFT OUTER JOIN 
		Event.vEventRule  ver ON ve.EventOriginId = ver.EventOriginId
		LEFT OUTER JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId 
		INNER JOIN  
		vManagedEntity vME 
		 on vME.managedentityrowid = ver.managedentityrowid 
			and ( 
				@Path = '[ALL]' 
				OR @Path is NULL 
				OR ( 
					Path in (select txt_value from dbo.FS_SEA_DCMS_ParseText2Table(@Path,',')) 
					OR Name in (select txt_value from dbo.FS_SEA_DCMS_ParseText2Table(@Path,',')) 
					)
					)
			and (@UserGroup is NULL OR
				 @UserGroup = '-1' OR
				(
				TopLevelHostManagedEntityRowID IN  ( 
				select TopLevelHostManagedEntityRowId FROM   dbo.FS_SEA_DCMS_GetComputerList (@UserGroup)  )    
				)
			) 
	 INNER JOIN vEventPublisher vep ON vep.EventPublisherRowId = ve.EventPublisherRowId  
	 INNER JOIN vEventChannel vec ON vec.EventChannelRowId = ve.EventChannelRowId
	
	 where ve.RN = 1
	 --group by TopLevelHostManagedEntityRowID,Path,Name, EventDisplayNumber,EventLevelId, DateTime,vEventDetail.RenderedDescription
order by TopHost,DateTime


	SET @Error = @@ERROR
	  
	  
	QuitError:
	  RETURN @Error  
END
GO


GRANT EXECUTE ON dbo.[FS_SEA_DCMS_EVENTS] TO OpsMgrReader
GO



