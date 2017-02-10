
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
exec FS_VRU_GetGroupList
*/
-- Date:		2016/4/21
-- =============================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_VRU_GetGroupList')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_VRU_GetGroupList] AS RETURN 1')
	END
GO

ALTER PROCEDURE dbo.FS_VRU_GetGroupList
WITH ENCRYPTION 
AS
BEGIN

  DECLARE @Error int
  DECLARE @ExecError int
  
  
	-- comment: sp_password 


SELECT ManagedEntityRowID,ManagedEntityTypeRowID,FullName,DisplayName
  FROM [vManagedEntity]
where managedentityrowid = toplevelhostmanagedentityRowid
and path is null
and Name is null
and ManagedEntityTypeRowId in 
		( select ManagedEntityTypeRowId from vManagedEntityType 
			where  ManagedEntityTypeSystemName like 'veeam%' 
			or ManagedEntityTypeSystemName like 'Group_%'
			or ManagedEntityTypeSystemName like '%.Group'
			)
and managedentityrowid in 
(
	select sourcemanagedentityrowid from vrelationship 
)
Order by DisplayName

 SET @Error = @@ERROR
 
 QuitError:
  RETURN @Error  
  
 
END
GO

GRANT Execute ON dbo.[FS_VRU_GetGroupList] TO OpsMgrReader
GO
