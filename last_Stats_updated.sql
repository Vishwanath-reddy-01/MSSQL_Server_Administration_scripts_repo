print '***When were Statistics last updated on all indexes? '
select 
			ObjectSchema = OBJECT_SCHEMA_NAME(s.object_id)
			,ObjectName = object_name(s.object_id) 
			,StatsName = s.name
			,sp.last_updated
			,idx.rowcnt CurrentRowCnt
			,sp.rows RowCntWhenStatsTaken
			,sp.rows_sampled
			,sp.modification_counter
			,pct_modified = format((1.0*sp.modification_counter / idx.rowcnt),'p')
			,LastStatsUpdatedWith = iif(sp.rows_sampled=sp.rows,'FullScan','Partial')
			,'UPDATE STATISTICS ['+ OBJECT_SCHEMA_NAME(s.object_id) + '].[' + object_name(s.object_id)  + '](' + s.name + ') WITH FULLSCAN'
		from sys.stats s cross apply sys.dm_db_stats_properties(s.object_id,s.stats_id) sp 
		join sys.objects o on s.object_id = o.object_id
		left join sys.sysindexes idx on idx.id = s.object_id and idx.indid in (0,1)
		where s.object_id>100 and o.schema_id!=4 /*sys*/ and idx.rowcnt>0
		order by modification_counter desc
