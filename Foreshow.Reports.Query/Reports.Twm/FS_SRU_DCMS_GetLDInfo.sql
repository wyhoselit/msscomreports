
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*

dbo.[FS_SRU_DCMS_GetLDInfo]

*/
-- Date:		2012/03/01
-- =============================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SRU_DCMS_GetLDInfo')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SRU_DCMS_GetLDInfo] AS RETURN 1')
	END
GO

ALTER PROCEDURE dbo.FS_SRU_DCMS_GetLDInfo
    @TopHostId nvarchar(max) = NULL,
	@Path nvarchar(max) = NULL,
	@Drive nvarchar(max) = NULL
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
,  Path
    ,[Server] = p.PropertyXml.value('(/Root//Property[@Guid="5C324096-D928-76DB-E9E7-E629DCC261B1"])[1]','nvarchar(max)') 
    ,[Disk Drive] = p.PropertyXml.value('(/Root//Property[@Guid="E0B1C8BE-C004-F892-3528-D9321D185910"])[1]','nvarchar(max)') 
   ,[Disk Capacity MB] = p.PropertyXml.value('(/Root//Property[@Guid="A90BE2DA-CEB3-7F1C-4C8A-6D09A6644650"])[1]','nvarchar(max)') 
	,[Disk Capacity B] = p.PropertyXml.value('(/Root//Property[@Guid="60C0B971-D523-6564-0BE5-E8649E194A25"])[1]','nvarchar(max)') 

  ,[Disk TypeNumber] = p.PropertyXml.value('(/Root//Property[@Guid="D2F59577-E34B-FC94-7ABA-38229C3DC2DC"])[1]','nvarchar(max)') 
  ,[Disk Type] = p.PropertyXml.value('(/Root//Property[@Guid="5D0624B0-2899-8948-924D-3E4CB24C21F5"])[1]','nvarchar(max)') 
 ,[File System] = p.PropertyXml.value('(/Root//Property[@Guid="689ECCA5-08F6-26C3-00E1-3F656A2AD05D"])[1]','nvarchar(max)') 
  ,p.PropertyXml 
FROM         vManagedEntity e
left join vManagedEntityProperty p on p.managedentityrowid = e.ManagedEntityRowId 

WHERE     (FullName LIKE '%logicaldisk%' ) and  todatetime is null
and( @TopHostId = '[ALL]' OR @TopHostId is NULL OR ( TopLevelHostManagedEntityRowId in (select int_value from dbo.FS_SRU_DCMS_ParseText2Table(@TopHostId,','))  ))
and( @Path = '[ALL]' OR @Path is NULL OR ( Path in (select txt_value from dbo.FS_SRU_DCMS_ParseText2Table(@Path,',')) OR Name in (select txt_value from dbo.FS_SRU_DCMS_ParseText2Table(@Path,',')) ))
and ( @Drive = '[ALL]' OR @Drive is NULL OR ( p.PropertyXml.value('(/Root//Property[@Guid="E0B1C8BE-C004-F892-3528-D9321D185910"])[1]','nvarchar(max)')   in (select txt_value from dbo.FS_SRU_DCMS_ParseText2Table(@Drive,',')) ))

SET @Error = @@ERROR
 
 QuitError:
  RETURN @Error  
  
 
END
GO

GRANT EXECUTE ON dbo.[FS_SRU_DCMS_GetLDInfo] TO OpsMgrReader
GO

