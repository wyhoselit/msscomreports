
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
exec FS_VRU_GetGroupList
SELECT * FROM [FS_VRU_GetComputerList] (
		--'368'
		'368' 
		-- '521'
		)
*/
-- Date:		2016/4/21
-- =============================================
IF OBJECT_ID ( N'dbo.FS_VRU_GetComputerList', N'TF' ) IS NOT NULL 
    DROP Function dbo.FS_VRU_GetComputerList;
GO


CREATE FUNCTION dbo.FS_VRU_GetComputerList
	(
	@UserGroup nvarchar(max) = Null
	)
RETURNS @retTable TABLE 
 (
 TopLevelHostManagedEntityRowId int 
 ,FullName nvarchar(max)
 ,Name nvarchar(2000)
 )
WITH ENCRYPTION 
AS
BEGIN
 
  
	-- comment: sp_password 

DECLARE @UserGroupMember  as varchar(100) 
select @UserGroupMember = 'Veeam.Virt.Extensions.VMware%' 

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
			sourcemanagedentityrowid in (select int_value from dbo.FS_VRU_ParseText2Table(@UserGroup,','))  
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
select  TopLevelHostManagedEntityRowId,FullName, DisplayName  from vmanagedentity where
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
Group By DisplayName,FullName,TopLevelHostManagedEntityRowId

RETURN  
 
END
GO

GRANT SELECT ON dbo.[FS_VRU_GetComputerList] TO OpsMgrReader
GO
