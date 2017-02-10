
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
exec FS_SNPTC_GetGroupList
*/
-- Date:		2015/6/10
-- =============================================
--IF OBJECT_ID ( 'dbo.FS_SNPTC_GetGroupList', 'P' ) IS NOT NULL 
--    DROP PROCEDURE dbo.FS_SNPTC_GetGroupList;
--GO
IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SNPTC_GetGroupList')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SNPTC_GetGroupList] AS RETURN 1')
	END
GO

ALTER PROCEDURE dbo.FS_SNPTC_GetGroupList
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
			where (
				ManagedEntityTypeSystemName like '%nix%computer%' 
			or ManagedEntityTypeSystemName like 'Group_%'
			or ManagedEntityTypeSystemName like '%.Group'
			)
			and NOT
			(
				ManagedEntityTypeSystemName like '%Windows%'
				or ManagedEntityTypeSystemName like 'Veeam%'
				or ManagedEntityTypeSystemName like '%AD%'
				or ManagedEntityTypeSystemName like '%SystemCenter%'
				or ManagedEntityTypeSystemName like '%SQLServer%'
				or ManagedEntityTypeSystemName like '%NetworkAdapter%'
				or ManagedEntityTypeSystemName like '%NetworkManage%'
			)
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

GRANT Execute ON dbo.[FS_SNPTC_GetGroupList] TO OpsMgrReader
GO
