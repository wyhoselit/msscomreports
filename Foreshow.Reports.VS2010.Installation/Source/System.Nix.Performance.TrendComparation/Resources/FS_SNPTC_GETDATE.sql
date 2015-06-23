SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Foreshow,Slowhand>
-- Date:		2015/6/10
/*
exec FS_SNPTC_GETDATE
	@StartDate = '2015/5/2 11:00'
	,@EndDate = '2015/5/9'
	,@Type =   'M' -- 'D'  --'M' 'D' 'W' 'Q'
*/

IF NOT EXISTS (SELECT * FROM sysobjects WHERE type = 'P' AND name = 'FS_SNPTC_GETDATE')
	BEGIN
		EXECUTE ('CREATE PROCEDURE dbo.[FS_SNPTC_GETDATE] AS RETURN 1')
	END
GO

ALTER
 PROCEDURE dbo.FS_SNPTC_GETDATE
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
		select @StartDate = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)
	if @EndDate is null
	select @EndDate =  DATEADD(MILLISECOND, -3, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) + 1, 0))
	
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
	select @StartDate = DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()), 0)
if @EndDate is null
	select @EndDate =  DATEADD(MILLISECOND, -3, DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()) + 1, 0))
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

GRANT EXECUTE ON dbo.FS_SNPTC_GETDATE TO OpsMgrReader
GO


/*

Begin
SELECT DATEADD(wk, DATEDIFF(wk, 6, '3/13/2014'), 6)

	select @StartDate =  DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)
End

if @EndDate is null
Begin
	If @Type = 'W' 
	SELECT @EndDate = DATEADD(wk, DATEDIFF(wk, 5, GETDATE() ), 5),
				@PreEndDate = DATEADD(DAY,@EndDate,7)
				

End
 
IF @CompareType = 'Q'
BEGIN
	set @PreStartDate = DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate) - 3 , 0)
	select DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate), 0)
	set @PreEndDate = DATEADD(MILLISECOND, -3, DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate), 0))
END

if @CompareType = 'M'
BEGIN
	set @PreStartDate = DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate) - (DATEDIFF(MONTH , @StartDate, @EndDate)+1)  , 0) --DATEDIFF(MONTH , @StartDate, @EndDate) 

	set @PreEndDate =  DATEADD(MILLISECOND, -3, DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate), 0))
END

IF @CompareType = 'D'
BEGIN
	select 	@PreEndDate =  DATEADD(MILLISECOND, -3, DATEADD(DAY, DATEDIFF(DAY, 0, @StartDate), 0)   )
	select @PreStartDate = DATEADD(DAY, DATEDIFF(DAY, 0, @StartDate) - (DATEDIFF(DAY , @StartDate, @EndDate)+1) , 0) --DATEADD(DAY, -1* DATEDIFF(DAY , @StartDate, @EndDate), @PreEndDate)
END


IF @CompareType = 'W'
BEGIN
	select 	@PreEndDate =  DATEADD(MILLISECOND, -3, DATEADD(DAY, DATEDIFF(DAY, 0, @StartDate), 0)   )
	select @PreStartDate = DATEADD(DAY, DATEDIFF(DAY, 0, @StartDate) - (DATEDIFF(DAY , @StartDate, @EndDate)+1) , 0) --DATEADD(DAY, -1* DATEDIFF(DAY , @StartDate, @EndDate), @PreEndDate)
END



select @StartDate, @EndDate, @CompareType , @PreStartDate, @PreEndDate


*/
/*

 SELECT DATEADD(month, DATEDIFF(month, 0, @StartDate), 0) AS StartOfMonth

--http://stackoverflow.com/questions/691022/how-to-determine-the-number-of-days-in-a-month-in-sql-server
 select datediff(day, dateadd(day, 1-day(@StartDate), @StartDate),
              dateadd(month, 1, dateadd(day, 1-day(@StartDate), @StartDate))), DATEDIFF(day, @startDate, @EndDate)+1,DATEDIFF(HH , @StartDate, @EndDate)/24;


select @datediff = DATEDIFF(HH , @StartDate, @EndDate);

select 	@PreEndDate = DATEADD(DAY, -1, @StartDate)
select @PreStartDate = DATEADD(hh, -@datediff, @PreEndDate)


select @StartDate, @EndDate, @datediff, @PreStartDate, @PreEndDate

--Month
*/