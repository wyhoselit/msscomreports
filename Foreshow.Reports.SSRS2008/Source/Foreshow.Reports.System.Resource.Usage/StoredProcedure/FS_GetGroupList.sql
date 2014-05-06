
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2010/12/15
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_GetGroupList', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_GetGroupList;
--GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_GetGroupList')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_GetGroupList] AS RETURN 1')
	END
GO

ALTER PROCEDURE dbo.FS_GetGroupList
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
and managedentityrowid in 
(
	select sourcemanagedentityrowid from vrelationship 
)
 SET @Error = @@ERROR
 
 QuitError:
  RETURN @Error  
  
 
END
GO

GRANT SELECT ON dbo.[FS_GetGroupList] TO OpsMgrReader
GO