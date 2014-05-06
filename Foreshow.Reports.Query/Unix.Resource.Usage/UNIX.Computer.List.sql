DECLARE @UserGroup  as varchar(100) 


select  * from vmanagedentity
where 
name is not null and
FullName like 'Microsoft.%nix.Computer:%'
--Microsoft.Unix.Computer:soccdp 


select @UserGroup = '-1'
select @UserGroup = ''
select @UserGroup = null


-- SSRS Start
DECLARE @UserGroupMember  as varchar(100) 
select @UserGroupMember =  'Microsoft.%nix.Computer:%'

declare @GroupList Table
(
 ManagedEntityRowID int,
ManagedEntityTypeRowID int,
FullName nvarchar(max),
DisplayName nvarchar(max)
)

insert into @GroupList
exec FS_GetGroupList_Unix


SELECT   '[ALL]' as Name
UNION
select  Name from vmanagedentity where
name is not null and
FullName like @UserGroupMember
and 
 managedentityrowid in
(
	select toplevelhostmanagedentityrowid from vmanagedentity where 
	 managedentityrowid in (
		select  targetmanagedentityrowid from vRelationship 
			where( 
			sourcemanagedentityrowid in (select int_value from dbo.fS_SRU_ParseText2Table(@UserGroup,','))  
			 OR @UserGroup='-1' OR @UserGroup = '' OR @UserGroup is null
			)
			and  sourcemanagedentityrowid in (select ManagedEntityRowID from @GroupList)
	)
) 
Group By Name
Order by Name



