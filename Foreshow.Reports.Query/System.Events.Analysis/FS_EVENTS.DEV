 Declare @StartDate as datetime
Declare @EndDate as datetime
Declare @UserGroup nvarchar(max) = Null
Declare @Path nvarchar(max) = NULL
Declare @EventIds nvarchar(max) 
	
 select @startdate ='2013/5/24', @enddate = '2013/5/25'

select @EventIds = null
			,@UserGroup = null
--			,@Path = 'ACS,ACS-2'



set nocount on
  DECLARE @Error int
  DECLARE @ExecError int
  if @EndDate is null set @EndDate = GETDATE()

Declare @TimeZoneOffset int
SELECT @TimeZoneOffset = DATEDIFF(MINUTE,GetDate(),GetUTCDate());
Declare @localZoneOffset int
SELECT @localZoneOffset = DATEDIFF(MINUTE,GetUTCDate(),GetDate());
 SET @Error = @@ERROR
--  IF @Error <> 0 GOTO QuitError

select toplevelhostmanagedentityrowid from vmanagedentity where 
 managedentityrowid in (
	select  targetmanagedentityrowid from vRelationship 
		where( 
		sourcemanagedentityrowid in (select int_value from dbo.fn_ParseText2Table_Event(@UserGroup,',')) 
		OR 
		( @UserGroup='-1' or @UserGroup is null )
	)
	)
	group by toplevelhostmanagedentityrowid
	order by TopLevelHostManagedEntityRowId

	select * from Event.vEvent



;WITH toplevelhost (toplevelhostmanagedentityrowid)
AS 
(
select toplevelhostmanagedentityrowid from vmanagedentity where 
 managedentityrowid in (
	select  targetmanagedentityrowid from vRelationship 
		where( 
		sourcemanagedentityrowid in (select int_value from dbo.fn_ParseText2Table_Event(@UserGroup,',')) 
		OR 
		( @UserGroup='-1' or @UserGroup is null )
	)
	)
	group by toplevelhostmanagedentityrowid
)

 SELECT  
vMe.*, 
	(select Name from vmanagedEntity TLH where TLH.managedEntityRowID = vME.TopLevelHostManagedEntityRowID)  as TopHost
	,vME.Path
	,Name
	,EventDisplayNumber
	,EventLevelId 
	,Datetime = Dateadd(minute,@localZoneOffset ,Datetime)  
	,ved.RenderedDescription as [EventDescription]
FROM
Event.vEvent ve
	LEFT OUTER JOIN 
	Event.vEventRule  ver ON ve.EventOriginId = ver.EventOriginId
	LEFT OUTER JOIN Event.vEventDetail  ved ON ve.EventOriginId = ved.EventOriginId 
	INNER JOIN  
	vManagedEntity vME 
	 on vME.managedentityrowid = ver.managedentityrowid 
		and ( 
			@Path = '[ALL]' 
			OR @Path is NULL 
			OR ( 
				Path in (select txt_value from dbo.fn_ParseText2Table_Event(@Path,',')) 
				OR Name in (select txt_value from dbo.fn_ParseText2Table_Event(@Path,',')) 
				)
				)
		and (@UserGroup is NULL OR
			 @UserGroup = '-1' OR
			(
			TopLevelHostManagedEntityRowID IN  ( 
			select TopLevelHostManagedEntityRowId FROM   toplevelhost  )    
			)
		) 
 INNER JOIN vEventPublisher vep ON vep.EventPublisherRowId = ve.EventPublisherRowId  
 where 
(datetime >= @StartDate and datetime <= @EndDate) 
 and 
 (@EventIds is NULL OR
	 @EventIds = '-1' OR
	 @EventIds = '' OR
	(
	EventDisplayNumber IN  ( 
	select int_value FROM   dbo.fn_ParseText2Table_Event(@EventIds,',')  )    
	)
) 
 --group by TopLevelHostManagedEntityRowID,Path,Name, EventDisplayNumber,EventLevelId, DateTime,vEventDetail.RenderedDescription
order by VME.path,DateTime

SET @Error = @@ERROR
  
  
QuitError:
--  RETURN @Error  
	Print @Error


 