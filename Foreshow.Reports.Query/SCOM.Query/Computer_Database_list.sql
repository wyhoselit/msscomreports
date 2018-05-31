select   Name,FullName  from vmanagedentity where
name is not null and
(
FullName like '%Computer:%'
or FullName like '%database%'
)
order by Fullname