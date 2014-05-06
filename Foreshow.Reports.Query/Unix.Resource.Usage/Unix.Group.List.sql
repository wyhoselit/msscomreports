declare @GroupList Table
(
 ManagedEntityRowID int,
ManagedEntityTypeRowID int,
FullName nvarchar(max),
DisplayName nvarchar(max)
)

insert into @GroupList
exec FS_GetGroupList_Unix

select * from @Grouplist

select  ManagedEntityRowID,DisplayName from @GroupList
where FullName like '%.%nix.%' or fullname like 'Group_%'
or FullName = 'Microsoft.Unix.ComputerGroup'
order by DisplayName

