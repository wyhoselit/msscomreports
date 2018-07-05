
exec Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet 
		@LanguageCode=N'CHT'
		,@StartDate='2018-01-01 07:12:00'
		,@EndDate='2018-05-31 07:12:00'
		,@Severity=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>'
		,@Priority=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>'
		,@ObjectList=N'<Data><Objects><Object Use="Self">144</Object></Objects></Data>'
		,@SiteName=NULL;

/*
sp_configure 'Show Advanced Options', 1
GO
RECONFIGURE
GO
sp_configure 'Ad Hoc Distributed Queries', 1
GO
RECONFIGURE
GO
*/

Declare @TempAlert Table
(
AlertName nvarchar(max),
Severity tinyint,
Priority tinyint,
ManagedEntityRowId int,
LastRaisedtime datetime,
FirstRaisedTime datetime,
AlertDescription nvarchar(max),
RepeatCount int,
SiteName nvarchar(max),
AlerProblemGuid uniqueIdentifier,
ManagedEntityDefaultName nvarchar(max),
ManagedEntityGuid uniqueIdentifier,
Path nvarchar(max),
DisplayName  nvarchar(max),
ManagementGroupDefaultName nvarchar(max),
ManagementGroupGuid uniqueIdentifier,
Image varbinary(max)
)

DECLARE @remotesql nvarchar(MAX),
           @localsql  nvarchar(MAX)
SELECT @remotesql = 'exec Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet 
		@LanguageCode=N''CHT'',@StartDate=''2018-01-01 07:12:00''
		,@EndDate=''2018-05-31 07:12:00''
		,@Severity=N''<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>''
		,@Priority=N''<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>''
		,@ObjectList=N''<Data><Objects><Object Use="Self">144</Object></Objects></Data>''
		,@SiteName=NULL
		';
		
   SELECT @localsql = 'SELECT * FROM OPENQUERY(LOCALSERVER, ' + 
                       '@remotesql'
   PRINT @localsql
 SELECT * FROM OPENROWSET('SQLNCLI', 'Server=(local)','@remotesql')
 
 
 EXEC sp_executesql @localsql
 
--insert into  @TempAlert 

/*
exec Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet 
		@LanguageCode=N'CHT'
		,@StartDate='2018-01-01 07:12:00'
		,@EndDate='2018-05-31 07:12:00'
		,@Severity=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>'
		,@Priority=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>'
		,@ObjectList=N'<Data><Objects><Object Use="Self">144</Object></Objects></Data>'
		,@SiteName=NULL


select * 
 FROM OPENROWSET('SQLNCLI', 'Server=(local);Trusted_Connection=yes;',
     'exec Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet 
		@LanguageCode=N''CHT'',@StartDate=''2018-01-01 07:12:00''
		,@EndDate=''2018-05-31 07:12:00''
		,@Severity=N''<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>''
		,@Priority=N''<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>''
		,@ObjectList=N''<Data><Objects><Object Use="Self">144</Object></Objects></Data>''
		,@SiteName=NULL
		'
)
*/

select * from @TempAlert;




/*

exec Microsoft_SystemCenter_DataWarehouse_Report_Library_AlertReportDataGet @LanguageCode=N'CHT',@StartDate='2018-01-01 07:12:00',@EndDate='2018-05-31 07:12:00',@Severity=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>',@Priority=N'<Data><Value>0</Value><Value>1</Value><Value>2</Value></Data>',@ObjectList=N'<Data><Objects><Object Use="Self">385</Object><Object Use="Self">425</Object><Object Use="Self">386</Object><Object Use="Self">426</Object><Object Use="Self">363</Object><Object Use="Self">417</Object><Object Use="Self">428</Object><Object Use="Self">409</Object><Object Use="Self">412</Object><Object Use="Self">430</Object><Object Use="Self">248</Object><Object Use="Self">252</Object><Object Use="Self">250</Object><Object Use="Self">251</Object><Object Use="Self">249</Object><Object Use="Self">253</Object><Object Use="Self">12</Object><Object Use="Self">29</Object><Object Use="Self">88</Object><Object Use="Self">18</Object><Object Use="Self">54</Object><Object Use="Self">351</Object><Object Use="Self">118</Object><Object Use="Self">131</Object><Object Use="Self">152</Object><Object Use="Self">352</Object><Object Use="Self">353</Object><Object Use="Self">355</Object><Object Use="Self">350</Object><Object Use="Self">169</Object><Object Use="Self">196</Object><Object Use="Self">161</Object><Object Use="Self">122</Object><Object Use="Self">158</Object><Object Use="Self">180</Object><Object Use="Self">108</Object><Object Use="Self">102</Object><Object Use="Self">192</Object><Object Use="Self">145</Object><Object Use="Self">147</Object><Object Use="Self">135</Object><Object Use="Self">154</Object><Object Use="Self">151</Object><Object Use="Self">166</Object><Object Use="Self">167</Object><Object Use="Self">165</Object><Object Use="Self">134</Object><Object Use="Self">279</Object><Object Use="Self">280</Object><Object Use="Self">208</Object><Object Use="Self">207</Object><Object Use="Self">204</Object><Object Use="Self">201</Object><Object Use="Self">206</Object><Object Use="Self">205</Object><Object Use="Self">156</Object><Object Use="Self">132</Object><Object Use="Self">164</Object><Object Use="Self">286</Object><Object Use="Self">285</Object><Object Use="Self">82</Object><Object Use="Self">216</Object><Object Use="Self">255</Object><Object Use="Self">259</Object><Object Use="Self">440</Object><Object Use="Self">4</Object><Object Use="Self">7</Object><Object Use="Self">420</Object><Object Use="Self">427</Object><Object Use="Self">162</Object><Object Use="Self">183</Object><Object Use="Self">47</Object><Object Use="Self">78</Object><Object Use="Self">23</Object><Object Use="Self">50</Object><Object Use="Self">33</Object><Object Use="Self">126</Object><Object Use="Self">127</Object><Object Use="Self">84</Object><Object Use="Self">170</Object><Object Use="Self">21</Object><Object Use="Self">58</Object><Object Use="Self">36</Object><Object Use="Self">53</Object><Object Use="Self">86</Object><Object Use="Self">75</Object><Object Use="Self">215</Object><Object Use="Self">254</Object><Object Use="Self">260</Object><Object Use="Self">437</Object><Object Use="Self">185</Object><Object Use="Self">210</Object><Object Use="Self">186</Object><Object Use="Self">121</Object><Object Use="Self">136</Object><Object Use="Self">99</Object><Object Use="Self">333</Object><Object Use="Self">567</Object><Object Use="Self">379</Object><Object Use="Self">422</Object><Object Use="Self">432</Object><Object Use="Self">378</Object><Object Use="Self">377</Object><Object Use="Self">365</Object><Object Use="Self">421</Object><Object Use="Self">376</Object><Object Use="Self">396</Object><Object Use="Self">431</Object><Object Use="Self">360</Object><Object Use="Self">359</Object><Object Use="Self">401</Object><Object Use="Self">93</Object><Object Use="Self">35</Object><Object Use="Self">80</Object><Object Use="Self">67</Object><Object Use="Self">62</Object><Object Use="Self">32</Object><Object Use="Self">57</Object><Object Use="Self">438</Object><Object Use="Self">60</Object><Object Use="Self">159</Object><Object Use="Self">368</Object><Object Use="Self">369</Object><Object Use="Self">370</Object><Object Use="Self">371</Object><Object Use="Self">372</Object><Object Use="Self">373</Object><Object Use="Self">366</Object><Object Use="Self">367</Object><Object Use="Self">410</Object><Object Use="Self">411</Object><Object Use="Self">381</Object><Object Use="Self">424</Object><Object Use="Self">380</Object><Object Use="Self">387</Object><Object Use="Self">388</Object><Object Use="Self">441</Object><Object Use="Self">76</Object><Object Use="Self">101</Object><Object Use="Self">502</Object><Object Use="Self">500</Object><Object Use="Self">504</Object><Object Use="Self">357</Object><Object Use="Self">358</Object><Object Use="Self">439</Object><Object Use="Self">72</Object><Object Use="Self">64</Object><Object Use="Self">27</Object><Object Use="Self">46</Object><Object Use="Self">176</Object><Object Use="Self">402</Object><Object Use="Self">436</Object><Object Use="Self">448</Object><Object Use="Self">449</Object><Object Use="Self">455</Object><Object Use="Self">15</Object><Object Use="Self">346</Object><Object Use="Self">347</Object><Object Use="Self">343</Object><Object Use="Self">344</Object><Object Use="Self">345</Object><Object Use="Self">361</Object><Object Use="Self">362</Object><Object Use="Self">423</Object><Object Use="Self">137</Object><Object Use="Self">48</Object><Object Use="Self">79</Object><Object Use="Self">470</Object><Object Use="Self">11</Object><Object Use="Self">334</Object><Object Use="Self">10</Object><Object Use="Self">2</Object><Object Use="Self">41</Object><Object Use="Self">403</Object><Object Use="Self">404</Object><Object Use="Self">5</Object><Object Use="Self">65</Object><Object Use="Self">31</Object><Object Use="Self">96</Object><Object Use="Self">38</Object><Object Use="Self">229</Object><Object Use="Self">261</Object><Object Use="Self">262</Object><Object Use="Self">490</Object><Object Use="Self">491</Object><Object Use="Self">492</Object><Object Use="Self">493</Object><Object Use="Self">174</Object><Object Use="Self">187</Object><Object Use="Self">209</Object><Object Use="Self">188</Object><Object Use="Self">55</Object><Object Use="Self">61</Object><Object Use="Self">104</Object><Object Use="Self">49</Object><Object Use="Self">40</Object><Object Use="Self">56</Object><Object Use="Self">30</Object><Object Use="Self">3</Object><Object Use="Self">8</Object><Object Use="Self">51</Object><Object Use="Self">43</Object><Object Use="Self">26</Object><Object Use="Self">103</Object><Object Use="Self">20</Object><Object Use="Self">303</Object><Object Use="Self">326</Object><Object Use="Self">313</Object><Object Use="Self">42</Object><Object Use="Self">109</Object><Object Use="Self">44</Object><Object Use="Self">95</Object><Object Use="Self">91</Object><Object Use="Self">94</Object><Object Use="Self">34</Object><Object Use="Self">92</Object><Object Use="Self">6</Object><Object Use="Self">83</Object><Object Use="Self">195</Object><Object Use="Self">155</Object><Object Use="Self">149</Object><Object Use="Self">240</Object><Object Use="Self">243</Object><Object Use="Self">429</Object><Object Use="Self">128</Object><Object Use="Self">199</Object><Object Use="Self">241</Object><Object Use="Self">246</Object><Object Use="Self">434</Object><Object Use="Self">129</Object><Object Use="Self">179</Object><Object Use="Self">124</Object><Object Use="Self">163</Object><Object Use="Self">182</Object><Object Use="Self">318</Object><Object Use="Self">297</Object><Object Use="Self">308</Object><Object Use="Self">321</Object><Object Use="Self">300</Object><Object Use="Self">309</Object><Object Use="Self">383</Object><Object Use="Self">382</Object><Object Use="Self">392</Object><Object Use="Self">418</Object><Object Use="Self">390</Object><Object Use="Self">399</Object><Object Use="Self">398</Object><Object Use="Self">391</Object><Object Use="Self">395</Object><Object Use="Self">419</Object><Object 
Use="Self">393</Object><Object Use="Self">389</Object><Object Use="Self">394</Object><Object Use="Self">397</Object><Object Use="Self">337</Object><Object Use="Self">338</Object><Object Use="Self">339</Object><Object Use="Self">336</Object><Object 
Use="Self">295</Object><Object Use="Self">37</Object><Object Use="Self">22</Object><Object Use="Self">106</Object><Object Use="Self">1</Object><Object Use="Self">405</Object><Object Use="Self">458</Object><Object Use="Self">460</Object><Object 
Use="Self">461</Object><Object Use="Self">462</Object><Object Use="Self">175</Object><Object Use="Self">171</Object><Object Use="Self">114</Object><Object Use="Self">181</Object><Object Use="Self">153</Object><Object Use="Self">406</Object><Object 
Use="Self">143</Object><Object Use="Self">123</Object><Object Use="Self">119</Object><Object Use="Self">198</Object><Object Use="Self">138</Object><Object Use="Self">116</Object><Object Use="Self">117</Object><Object Use="Self">141</Object><Object 
Use="Self">120</Object><Object Use="Self">140</Object><Object Use="Self">139</Object><Object Use="Self">133</Object><Object Use="Self">168</Object><Object Use="Self">173</Object><Object Use="Self">142</Object><Object Use="Self">125</Object><Object 
Use="Self">375</Object><Object Use="Self">384</Object><Object Use="Self">374</Object><Object Use="Self">157</Object><Object Use="Self">315</Object><Object Use="Self">323</Object><Object Use="Self">328</Object><Object Use="Self">330</Object><Object 
Use="Self">331</Object><Object Use="Self">332</Object><Object Use="Self">501</Object><Object Use="Self">503</Object><Object Use="Self">505</Object><Object Use="Self">16</Object><Object Use="Self">45</Object><Object Use="Self">24</Object><Object 
Use="Self">408</Object><Object Use="Self">469</Object><Object Use="Self">559</Object><Object Use="Self">236</Object><Object Use="Self">237</Object><Object Use="Self">238</Object><Object Use="Self">239</Object><Object Use="Self">245</Object><Object Use="Self">348</Object><Object Use="Self">468</Object><Object Use="Self">465</Object><Object Use="Self">443</Object><Object Use="Self">558</Object><Object Use="Self">413</Object><Object Use="Self">414</Object><Object Use="Self">415</Object><Object Use="Self">416</Object><Object Use="Self">433</Object><Object Use="Self">464</Object><Object Use="Self">561</Object><Object Use="Self">115</Object><Object Use="Self">130</Object><Object Use="Self">144</Object><Object Use="Self">150</Object><Object Use="Self">178</Object><Object Use="Self">200</Object><Object Use="Self">349</Object><Object Use="Self">566</Object><Object Use="Self">232</Object><Object Use="Self">233</Object><Object Use="Self">234</Object><Object Use="Self">235</Object><Object Use="Self">244</Object><Object Use="Self">292</Object><Object Use="Self">293</Object><Object Use="Self">356</Object><Object Use="Self">98</Object><Object Use="Self">90</Object><Object Use="Self">111</Object><Object Use="Self">172</Object><Object Use="Self">110</Object><Object Use="Self">271</Object><Object Use="Self">242</Object><Object Use="Self">63</Object><Object Use="Self">301</Object><Object Use="Self">324</Object><Object Use="Self">311</Object><Object Use="Self">305</Object><Object Use="Self">322</Object><Object Use="Self">310</Object><Object Use="Self">294</Object><Object Use="Self">73</Object><Object Use="Self">71</Object><Object Use="Self">354</Object><Object Use="Self">272</Object><Object Use="Self">69</Object><Object Use="Self">112</Object><Object Use="Self">290</Object><Object Use="Self">266</Object><Object Use="Self">335</Object><Object Use="Self">267</Object><Object Use="Self">268</Object><Object Use="Self">269</Object><Object Use="Self">340</Object><Object Use="Self">264</Object><Object Use="Self">341</Object><Object Use="Self">263</Object><Object Use="Self">342</Object><Object Use="Self">265</Object><Object Use="Self">273</Object><Object Use="Self">281</Object><Object Use="Self">282</Object><Object 
Use="Self">283</Object><Object Use="Self">291</Object><Object Use="Self">278</Object><Object Use="Self">287</Object><Object Use="Self">274</Object><Object Use="Self">270</Object><Object Use="Self">275</Object><Object Use="Self">288</Object><Object 
Use="Self">289</Object><Object Use="Self">296</Object><Object Use="Self">284</Object><Object Use="Self">276</Object><Object Use="Self">277</Object><Object Use="Self">160</Object><Object Use="Self">494</Object><Object Use="Self">495</Object><Object 
Use="Self">496</Object><Object Use="Self">497</Object><Object Use="Self">498</Object><Object Use="Self">499</Object><Object Use="Self">19</Object><Object Use="Self">68</Object><Object Use="Self">81</Object><Object Use="Self">105</Object><Object 
Use="Self">97</Object><Object Use="Self">107</Object><Object Use="Self">85</Object><Object Use="Self">89</Object><Object Use="Self">100</Object><Object Use="Self">407</Object><Object Use="Self">25</Object><Object Use="Self">28</Object><Object 
Use="Self">59</Object><Object Use="Self">113</Object><Object Use="Self">87</Object><Object Use="Self">52</Object><Object Use="Self">317</Object><Object Use="Self">304</Object><Object Use="Self">307</Object><Object Use="Self">74</Object><Object 
Use="Self">70</Object><Object Use="Self">39</Object><Object Use="Self">184</Object><Object Use="Self">66</Object><Object Use="Self">202</Object><Object Use="Self">203</Object><Object Use="Self">9</Object><Object Use="Self">77</Object><Object 
Use="Self">562</Object><Object Use="Self">528</Object><Object Use="Self">523</Object><Object Use="Self">524</Object><Object Use="Self">531</Object><Object Use="Self">565</Object><Object Use="Self">529</Object><Object Use="Self">563</Object><Object 
Use="Self">564</Object><Object Use="Self">568</Object><Object Use="Self">525</Object><Object Use="Self">527</Object><Object Use="Self">526</Object><Object Use="Self">530</Object><Object Use="Self">540</Object><Object Use="Self">533</Object><Object 
Use="Self">541</Object><Object Use="Self">542</Object><Object Use="Self">560</Object><Object Use="Self">537</Object><Object Use="Self">548</Object><Object Use="Self">544</Object><Object Use="Self">538</Object><Object Use="Self">543</Object><Object Use="Self">539</Object><Object Use="Self">545</Object><Object Use="Self">549</Object><Object Use="Self">535</Object><Object Use="Self">536</Object><Object Use="Self">534</Object><Object Use="Self">553</Object><Object Use="Self">554</Object><Object Use="Self">555</Object><Object Use="Self">556</Object><Object Use="Self">557</Object><Object Use="Self">550</Object><Object Use="Self">546</Object><Object Use="Self">547</Object><Object Use="Self">551</Object><Object Use="Self">532</Object><Object Use="Self">552</Object><Object Use="Self">400</Object><Object Use="Self">13</Object><Object Use="Self">14</Object><Object Use="Self">146</Object><Object Use="Self">177</Object><Object Use="Self">148</Object><Object Use="Self">193</Object><Object Use="Self">194</Object><Object Use="Self">220</Object><Object Use="Self">221</Object><Object Use="Self">222</Object><Object Use="Self">223</Object><Object Use="Self">224</Object><Object Use="Self">225</Object><Object Use="Self">214</Object><Object Use="Self">212</Object><Object Use="Self">213</Object><Object Use="Self">227</Object><Object Use="Self">226</Object><Object Use="Self">228</Object><Object Use="Self">211</Object><Object Use="Self">218</Object><Object Use="Self">219</Object><Object Use="Self">17</Object><Object Use="Self">189</Object><Object Use="Self">217</Object><Object Use="Self">247</Object><Object Use="Self">256</Object><Object Use="Self">257</Object><Object Use="Self">258</Object><Object Use="Self">435</Object><Object Use="Self">442</Object><Object Use="Self">197</Object></Objects></Data>',@SiteName=NULL


*/