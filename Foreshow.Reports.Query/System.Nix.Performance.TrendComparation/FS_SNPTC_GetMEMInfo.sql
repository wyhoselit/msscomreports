
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>

/*
exec FS_SNPTC_GetMEMInfo
*/

-- Date:		2014/03/17
-- =============================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SNPTC_GetMEMInfo')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SNPTC_GetMEMInfo] AS RETURN 1')
	END
GO

ALTER PROCEDURE dbo.FS_SNPTC_GetMEMInfo
    @TopHostId nvarchar(max) = NULL,
	@Path nvarchar(max) = NULL
WITH ENCRYPTION 
AS
BEGIN

  DECLARE @Error int
  DECLARE @ExecError int
  
    IF @Error <> 0 GOTO QuitError
;
	-- comment: sp_password 
SELECT   
	TopLevelHostManagedEntityRowId   
	,Path
	,[Server] = p.PropertyXml.value('(/Root//Property[@Guid="5C324096-D928-76DB-E9E7-E629DCC261B1"])[1]','nvarchar(max)') --Principal Name
	,[Physical Memory (KB)] = p.PropertyXml.value('(/Root//Property[@Guid="D2012547-6EEF-FFCF-EF83-316AEFF4F079"])[1]','nvarchar(max)') --Physical Memory (KB)
	,[Physical Memory (MB)] = p.PropertyXml.value('(/Root//Property[@Guid="D2012547-6EEF-FFCF-EF83-316AEFF4F079"])[1]','nvarchar(max)')/1024 --Physical Memory (KB)
	,p.PropertyXml 
FROM         vManagedEntity e
left join vManagedEntityProperty p on p.managedentityrowid = e.ManagedEntityRowId 

where FullName like 'Microsoft.Windows.OperatingSystem:%'  and  todatetime is null
and( @TopHostId = '[ALL]' OR @TopHostId is NULL OR ( TopLevelHostManagedEntityRowId in (select int_value from dbo.FS_SNPTC_ParseText2Table(@TopHostId,','))  ))
and( @Path = '[ALL]' OR @Path is NULL OR ( Path in (select txt_value from dbo.FS_SNPTC_ParseText2Table(@Path,',')) OR Name in (select txt_value from dbo.FS_SNPTC_ParseText2Table(@Path,',')) ))

SET @Error = @@ERROR
 
 QuitError:
  RETURN @Error  
  
 
END
GO

GRANT EXECUTE ON dbo.[FS_SNPTC_GetMEMInfo] TO OpsMgrReader
GO

