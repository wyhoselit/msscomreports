
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
exec FS_FPG_GetGroupList
SELECT * FROM [FS_FPG_GetComputerList] 
		--('ERP')
		--('E-Mail')
		--('Database')
		--('OA')
		('Web')
*/
-- Date:		20161125
-- =============================================
IF OBJECT_ID ( N'dbo.FS_FPG_GetComputerList', N'TF' ) IS NOT NULL 
    DROP Function dbo.FS_FPG_GetComputerList;
GO


CREATE FUNCTION dbo.FS_FPG_GetComputerList
	(
	@UserGroup nvarchar(max) = Null
	)
RETURNS @retTable TABLE 
 (
 TopLevelHostManagedEntityRowId int 
 ,Name varchar(2000)
 )
WITH ENCRYPTION 
AS
BEGIN
 
  
	-- comment: sp_password 

DECLARE @UserGroupMember  as varchar(100) 
select @UserGroupMember = 'Microsoft.Windows.Computer:%' 


declare @UserGroupList Table
(
ManagedEntityRowID int
, DisplayName  varchar(max) 
);
insert into @UserGroupList
SELECT ManagedEntityRowID,DisplayName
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
and DisplayName in  (select txt_value from dbo.FS_FPG_ParseText2Table(@UserGroup,','))  


	
declare @RelationH Table
(
RelationshipRowId int
, SourceManagedEntityRowId int
, TargetManagedEntityRowId int
, RelationshipTypeRowId int
, HierarchyLevel int
)


;WITH RelationHierarchy ( RelationshipRowId, SourceManagedEntityRowId, TargetManagedEntityRowId, RelationshipTypeRowId, HierarchyLevel) AS
(
		select  
		RelationshipRowId, SourceManagedEntityRowId, TargetManagedEntityRowId, RelationshipTypeRowId
		, HierarchyLevel =1
		 from vRelationship 
			where( 
			sourcemanagedentityrowid in (select ManagedEntityRowID from @UserGroupList)  
			 OR @UserGroup='-1' OR @UserGroup = '' OR @UserGroup is null
			 )
			 UNION ALL
			 -- Recursive step
		select  
		r.RelationshipRowId, r.SourceManagedEntityRowId, r.TargetManagedEntityRowId, r.RelationshipTypeRowId
		, HierarchyLevel = rh.HierarchyLevel +1
		 from vRelationship 	r
			INNER JOIN RelationHierarchy rh ON
			r.SourceManagedEntityRowId = rh.TargetManagedEntityRowId 		 
			 and rh.RelationshipTypeRowId 
			 in (
					select RelationshipTypeRowId 
					from RelationshipType 
					where RelationshipTypeSystemName =  'Microsoft.SystemCenter.InstanceGroupContainsEntities'
					)
)
--86 RelationshipTypeSystemName	Microsoft.SystemCenter.InstanceGroupContainsEntities
-- RelationshipTypeDefaultName	Contains Entities
-- RelationshipTypeDefaultDescription Relationship between an instance group and the entities that it contains
		


insert into @RelationH
select * from 	RelationHierarchy	
option (maxrecursion 10);
		
insert into @retTable
select  TopLevelHostManagedEntityRowId, Name  from vmanagedentity where
name is not null and
FullName like @UserGroupMember
and 
 managedentityrowid in
(
	select toplevelhostmanagedentityrowid from vmanagedentity where 
	 managedentityrowid in (
		select  targetmanagedentityrowid from @RelationH
	)
	
) 
Group By Name,TopLevelHostManagedEntityRowId

RETURN  
 
END
GO

GRANT SELECT ON dbo.[FS_FPG_GetComputerList] TO OpsMgrReader
GO
-- GO Need enter