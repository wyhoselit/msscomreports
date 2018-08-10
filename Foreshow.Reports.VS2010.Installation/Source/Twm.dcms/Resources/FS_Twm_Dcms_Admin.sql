
-- =============================================
-- Author:		<Foreshow,Slowhand>
/*
select * from fs_dcmsContacts;

	select Admin = dbo.FS_Twm_Dcms_Admin('FSRD-SQL2016.FSRD.Foreshow' ,'FSRD-SQL2016.FSRD.Foreshow','SQL Server 2016 Event Log Collection Target');
	select Admin =  dbo.FS_Twm_Dcms_Admin('FSHCVPN' ,default,default);
	select  Admin = dbo.FS_Twm_Dcms_Admin('FSHCVPN' ,'OperationsManagerTPGCN',default);
	select  Admin = dbo.FS_Twm_Dcms_Admin('FSRD-SQL2016.FSRD.Foreshow;MSSQLSERVER' ,'OperationsManagerTPGCN','SQL Server 2016 DB');
*/
-- Date:		2018/6/13
-- =============================================


IF OBJECT_ID ( N'dbo.FS_Twm_Dcms_Admin', N'FN' ) IS NOT NULL 
    DROP Function dbo.FS_Twm_Dcms_Admin;
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

CREATE FUNCTION FS_Twm_Dcms_Admin
( @path nvarchar(1000), @defaultname nvarchar(1000) ='', @displayname nvarchar(1000) ='' )
RETURNS nvarchar(1000)
AS
BEGIN
declare @Admin nvarchar(1000)

select @Admin = isnull((
select top 1 Adm1 from Fs_DcmsContacts dcms where @path like '%' + dcms.Hostname +'%'
			and @defaultname = dcms.Db_name
			order by Db_name desc),
			 ( select top 1 Adm1 from Fs_DcmsContacts dcms where (dcms.Db_name ='' or dcms.Db_name is null ) 
			 and( @path like '%' + dcms.Hostname +'%'
			or @defaultname = dcms.Hostname
			or @displayname = dcms.Hostname)
			));
			
		
	return @Admin
END
GO


GRANT EXECUTE ON dbo.FS_Twm_Dcms_Admin TO OpsMgrReader
GO
