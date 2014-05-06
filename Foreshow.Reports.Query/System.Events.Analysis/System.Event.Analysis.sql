 DECLARE @startdate as datetime 
 DECLARE @enddate as datetime 


Declare @Servers nchar(100)
Declare @UserGroup nchar(100)
Declare @EventIds nchar(1000)

select @StartDate = DATEADD(dd,-21, GETDATE()) ,
		@Servers = 'ems'
		--,@EventIds = '6008, 6005'





Declare @TempEvent Table
(
TopHost nvarchar(max),
EventDisplayNumber nvarchar(max),
EventLevelId int,
Datetime datetime,
EventDescription nvarchar(max)
)

insert into @TempEvent
exec dbo.FS_EVENTS @StartDate, @Enddate, @UserGroup, @Servers, @EventIds


select * from @TempEvent
order by path,DateTime
