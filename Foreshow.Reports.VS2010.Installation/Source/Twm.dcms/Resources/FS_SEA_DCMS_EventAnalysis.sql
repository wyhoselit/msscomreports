
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2018/7/4
/*
EXEC 	[dbo].[FS_SEA_DCMS_EventAnalysis]
		@StartDate = '2018/7/1'
		,@EndDate = '2013/5/27'
		,@UserGroup='137'
		,@Servers = '[ALL]'
		-- ,@EventIds = '6008, 6005'
		 ,@EventLevels = '1'
*/
-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SEA_DCMS_EventAnalysis')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SEA_DCMS_EventAnalysis] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SEA_DCMS_EventAnalysis
	@StartDate datetime,
	@EndDate datetime = NULL,
	@UserGroup nvarchar(max) = Null,
	@Servers nvarchar(max) = NULL,
	@EventIds nchar(1000) =NULL,
	@EventLevels nvarchar(max) = NULL,
	@EventChannels nvarchar(max) = NULL
WITH ENCRYPTION 
AS
BEGIN




Declare @TempEvent Table
(
TopHost nvarchar(max),
EventDisplayNumber nvarchar(max),
EventLevelId int,
EventChannelTitle nvarchar(max),
Datetime datetime,
EventDescription nvarchar(max)
)

insert into @TempEvent
exec dbo.FS_SEA_DCMS_EVENTS 
		@StartDate, @Enddate, 
		@UserGroup, @Servers, 
		@EventIds, @EventLevels, @EventChannels


select *, Admin = dbo.FS_Twm_Dcms_Admin(TopHost, default, default) from @TempEvent
order by TopHost,DateTime

END
GO

GRANT EXECUTE ON dbo.[FS_SEA_DCMS_EventAnalysis] TO OpsMgrReader
GO


