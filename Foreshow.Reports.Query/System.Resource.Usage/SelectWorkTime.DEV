--WorkHours

;with t as (
select 0 x 
union all 
select x + 1
from t
where x < 23)
select [val]=x, [Label] = CAST(x AS nvarchar(2))+'H~'+ CAST(x+1 AS nvarchar(2)) +'H'
from t

--DefaultHours
;with t as (select 8 x
union all 
select x + 1
from t
where x < 17)
select [Hour] = x
from t


-- Join(Parameters!PerfHours.Value,"H, ") & "H"
