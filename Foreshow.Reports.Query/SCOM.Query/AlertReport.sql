
 --=Code.FormatString(Code.GetLocTable("LT_Report").GetString("R.ObjectFormatLine1", "{0}: {1}"), 
-- Fields!DisplayName.Value, 
 -- Fields!ManagedEntityDefaultName.Value)
 --Displayname
    --ISNULL(vDisplayString.Name,vManagedEntityType.ManagedEntityTypeDefaultName)AS DisplayName,
    --ManagedEntityDefaultName
	-- 	vManagedEntity.ManagedEntityDefaultName
	
 select 
  vManagementGroup.ManagementGroupDefaultName
 , DisplayName = vDisplayString.Name
 ,ManagedEntityDefaultName
 , vManagedEntity.Path
  from vManagedEntity INNER JOIN
         vManagedEntityType ON vManagedEntity.ManagedEntityTypeRowId = vManagedEntityType.ManagedEntityTypeRowId INNER JOIN
         vManagementGroup ON vManagedEntity.ManagementGroupRowId = vManagementGroup.ManagementGroupRowId LEFT OUTER JOIN
	     vDisplayString ON vManagedEntityType.ManagedEntityTypeGuid = vDisplayString.ElementGuid
			and vDisplayString.LanguageCode in ('ENU','CHT')
	     group by vDisplayString.Name, ManagedEntityDefaultName, vManagementGroup.ManagementGroupDefaultName
 , vManagedEntity.Path


 --=Code.FormatString(Code.GetLocTable("LT_Report").GetString("R.ObjectFormatLine2", "{0} {1}"), 
 -- Fields!ManagementGroupDefaultName.Value, 
--	vManagementGroup.ManagementGroupDefaultName,
 -- Code.NullFormatString(Code.GetLocTable("LT_Report").GetString("R.ObjectFormatLine2Path", "| {0}"), Fields!Path.Value))
 --	--Fields!Path.Value
--	vManagedEntity.Path, 
 
    

	     
exec Microsoft_SystemCenter_DataWarehouse_Report_Library_ReportObjectList @ObjectList=N'<Data><Objects><Object Use="Self">134</Object></Objects></Data>',@LanguageCode=N'CHT'


exec Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet @LanguageCode=N'CHT',@StartDate='2016-01-01 01:48:00',@EndDate='2018-05-31 01:48:00',@Severity=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>',@Priority=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>',@ObjectList=N'<Data><Objects><Object Use="Self">134</Object></Objects></Data>',@SiteName=NULL

