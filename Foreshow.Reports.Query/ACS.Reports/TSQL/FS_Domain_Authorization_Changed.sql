
DECLARE	@return_value int
DECLARE @StartDate datetime, @EndDate Datetime
select @StartDate = dateadd(dd,-2,getdate()),@EndDate = dateadd(dd,-1,getdate())
select @StartDate = '2011/5/9',@EndDate = dateadd(dd,-1,getdate())


select item from dbo.fn_DelimitedSplit8K('ROGZIQ\ROGK-K13$',',')


EXEC	 [dbo].[FS_Domain_Authorization_Changed]
		@StartDate,
		@EndDate,
		@AgentMachine = 'ROGZIQ\ROGK-K13$,ROGZIQ\ROG$',
		@user_SID = '[ALL]',
		@UserDomain = '[ALL]',
		@UserAccount ='',
		@target_SID =  '[ALL]',
		@targetDomain = '[ALL]',
		@targetUser = ''

GO

