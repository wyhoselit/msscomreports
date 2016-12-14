SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2014/3/17
/*
exec FS_QDB_GETDATE
	@StartDate = '2014/3/2 11:00'
	,@EndDate = '2014/4/9'
	,@Type =   'M' -- 'D'  --'M' 'D' 'W' 'Q'
	exec FS_QDB_GETDATE @StartDate='2016-06-14 00:00:00',@EndDate=NULL,@Type=N'M'
	
*/

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_QDB_GETDATE')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_QDB_GETDATE] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_QDB_GETDATE
	@StartDate datetime = NULL,
	@EndDate datetime =NULL,
	@Type nvarchar(10)  = 'M'
WITH ENCRYPTION 
AS
BEGIN
 
Declare @PreStartDate datetime
Declare @PreEndDate  datetime
declare @diff int

if @Type = 'M' or @Type ='Month'
Begin	
	If @StartDate is null
		select @StartDate = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) -1, 0)
	if @EndDate is null
	select @EndDate =  DATEADD(MILLISECOND, -3, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) , 0))
	
	--set start date to first day and last date to last day
	select @StartDate = DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate), 0)
			,@EndDate =  DATEADD(MILLISECOND, -3, DATEADD(MONTH, DATEDIFF(MONTH, 0, @EndDate) + 1, 0))
	
	set @diff = DATEDIFF(M, @StartDate, @EndDate)+1;
	set @PreStartDate = DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate)- @diff , 0)
	set @PreEndDate = DATEADD(MILLISECOND, -3, @StartDate)
End



if @Type = 'W' or @Type ='Week'
Begin	
If @StartDate is null
	select @StartDate = DATEADD(wk, DATEDIFF(wk, 6, GETDATE()), 6) 
if @EndDate is null
	select @EndDate =  DATEADD(MILLISECOND, -3, DATEADD(wk, DATEDIFF(wk, 5, GETDATE() ), 5) )

	--set start date to first day and last date to last day
	select @StartDate = DATEADD(DAY, DATEDIFF(DAY, 0, DATEADD(wk, DATEDIFF(wk, 6, @StartDate), 6)  ), 0)
			,@EndDate =  DATEADD(MILLISECOND, -3, DATEADD(DAY, DATEDIFF(DAY, 0,  DATEADD(wk, DATEDIFF(wk, 5, @EndDate ), 5)  ) + 1, 0))
	
	set @diff = DATEDIFF(DAY, @StartDate, @EndDate)+1;
	
	set @PreEndDate =  DATEADD(MILLISECOND, -3, DATEADD(DAY, DATEDIFF(DAY, 0, @StartDate), 0)   )
	set @PreStartDate = DATEADD(DAY, DATEDIFF(DAY, 0, @StartDate) -@diff  , 0) --DATEADD(DAY, -1* DATEDIFF(DAY , @StartDate, @EndDate), @PreEndDate)
End


if @Type = 'D' or @Type ='Day'
Begin	
If @StartDate is null
	select @StartDate = DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()) -1, 0)
if @EndDate is null
	select @EndDate =  DATEADD(MILLISECOND, -3, DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()) , 0))
	--set start date to first day and last date to last day
	select @StartDate = DATEADD(DAY, DATEDIFF(DAY, 0, @StartDate), 0)
			,@EndDate =  DATEADD(MILLISECOND, -3, DATEADD(DAY, DATEDIFF(DAY, 0, @EndDate) + 1, 0))
	
	set @diff = DATEDIFF(DAY, @StartDate, @EndDate)+1;
	set @PreStartDate = DATEADD(DAY, DATEDIFF(DAY, 0, @StartDate) - @diff  , 0) --DATEADD(DAY, -1* DATEDIFF(DAY , @StartDate, @EndDate), @PreEndDate)
	set @PreEndDate =  DATEADD(MILLISECOND, -3, DATEADD(DAY, DATEDIFF(DAY, 0, @StartDate), 0)   )

End



select StartDate =  @startdate,
		  EndDate = @EndDate,
		  PreStartDate = @PreStartDate,
		 PreEndDate = @PreEndDate,
		 Typed = @Type 
END
GO
