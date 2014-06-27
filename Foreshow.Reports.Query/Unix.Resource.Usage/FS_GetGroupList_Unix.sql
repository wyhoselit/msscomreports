
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2013/11/6
-- =============================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_GetGroupList_Unix')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_GetGroupList_Unix] AS RETURN 1')
	END
GO

ALTER PROCEDURE dbo.FS_GetGroupList_Unix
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
			where  ManagedEntityTypeSystemName like '%computer%' 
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


GRANT EXECUTE ON dbo.[FS_GetGroupList_Unix] TO OpsMgrReader
GO


