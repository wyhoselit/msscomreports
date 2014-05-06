IF OBJECT_ID ( N'dbo.FS_isMatchUser', N'FN' ) IS NOT NULL 
    DROP Function dbo.FS_isMatchUser;
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

CREATE FUNCTION FS_isMatchUser
(@User nvarchar(1000)
, @matchString nvarchar(max) )
RETURNS Boolean
AS
BEGIN
declare @Return Boolean
set @Return = false

	select * from @matchString
	

	return @Return
END
