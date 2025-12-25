CREATE TABLE sls_chnl_dev.temp_subs_rech_per_group_202512 AS
WITH 
	prepaid_update as (
SELECT
	aa.data_type,aa.bnum_msisdn as msisdn,		
case when aa.report_group='TRADITIONAL' then 'TERRITORY' 		
	when aa.channel_group='DIRECT' then 'DIRECT'	
	ELSE aa.report_group end report_group,			
sum(aa.total_trx)total_trx,sum(aa.total_amount)total_amount		
from		
(		
	select 'SP_Prepaid' as data_type, yy.bnum_msisdn,		
	case when (yy.ngrs_flag in('MKIOS','NM','M','','NA','N/A','PHYV','EVDR') or yy.ngrs_flag is null) then 'TRADITIONAL'	
	when (yy.ngrs_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) in('DEALER','FISIK','OUTLET')) then 'TRADITIONAL' else 'MODERN' end as report_group,	
	case when yy.ngrs_flag in('URP','NU','U') and ab.channel_group is null then 'OTHERS'	
	when (yy.ngrs_flag in('MKIOS','NM','M','','NA','N/A') or yy.ngrs_flag is null) and yy.upstream_name like '%ADOL%' then 'AD ONLINE' 	
	when (yy.ngrs_flag in('MKIOS','NM','M','','NA','N/A') or yy.ngrs_flag is null) and yy.upstream_name not like '%ADOL%' then 'OUTLET'	
	when (yy.ngrs_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'DEALER') then 'AD ONLINE'	
	when (yy.ngrs_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'OUTLET') then 'OUTLET'	
	when (yy.ngrs_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'FISIK') or yy.ngrs_flag='PHYV' then 'V. FISIK'	
	when yy.ngrs_flag = 'EVDR' then 'E-VOUCHER'	
	when ab.channel_group is not null and ab.report_type='OTHERS' then ab.channel_group	
	when ab.channel_group is not null and ab.report_type<>'OTHERS' then ab.report_type	
	ELSE 'OTHERS' end as channel_group,		
	sum(yy.trx_rech) as total_trx,sum(yy.rech) as total_amount
	from smy.rech_merge_dd yy left outer join sls_chnl.channel_upstreamname_senderuserid_reff ab on upper(trim(yy.upstream_name))=upper(trim(ab.id)) and yy.ngrs_flag=ab.source_type	
	left outer join ( select mitra_name, mitra_code from sls_chnl.channel_mitra_adol_ref where mitra_status in ('Live')) c on yy.c_number = c.mitra_code	
	left outer join 	
	(	select * from sls_chnl.channel_aggregator_partner_reff where last_update='2025-05-01') cd on upper(ab.channel_name)=upper(cd.mitra)
	where (yy.event_date between '2025-12-01'and '2025-12-31') and yy.mm_closing_flag=1	
	group by SUBSTRING(yy.trx_date,1,7),yy.bnum_msisdn,
	case when (yy.ngrs_flag in('MKIOS','NM','M','','NA','N/A','PHYV','EVDR') or yy.ngrs_flag is null) then 'TRADITIONAL'	
	when (yy.ngrs_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) in('DEALER','FISIK','OUTLET')) then 'TRADITIONAL' else 'MODERN' end,	
	case when yy.ngrs_flag in('URP','NU','U') and ab.channel_group is null then 'OTHERS'	
	when (yy.ngrs_flag in('MKIOS','NM','M','','NA','N/A') or yy.ngrs_flag is null) and yy.upstream_name like '%ADOL%' then 'AD ONLINE' 	
	when (yy.ngrs_flag in('MKIOS','NM','M','','NA','N/A') or yy.ngrs_flag is null) and yy.upstream_name not like '%ADOL%' then 'OUTLET'	
	when (yy.ngrs_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'DEALER') then 'AD ONLINE'	
	when (yy.ngrs_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'OUTLET') then 'OUTLET'	
	when (yy.ngrs_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'FISIK') or yy.ngrs_flag='PHYV' then 'V. FISIK'	
	when yy.ngrs_flag = 'EVDR' then 'E-VOUCHER'	
	when ab.channel_group is not null and ab.report_type='OTHERS' then ab.channel_group	
	when ab.channel_group is not null and ab.report_type<>'OTHERS' then ab.report_type	
	ELSE 'OTHERS' end	
) as aa		
group by aa.data_type,aa.bnum_msisdn,			
case when aa.report_group='TRADITIONAL' then 'TERRITORY' 		
	when aa.channel_group='DIRECT' then 'DIRECT'	
	ELSE aa.report_group end	
	),
byu_update as
	(
	select aa.data_type,aa.msisdn,																																															
	case when aa.report_group='TRADITIONAL' then 'TERRITORY' 																								
	when aa.channel_group='DIRECT' then 'DIRECT'																							
	ELSE aa.report_group end report_group,																																															
sum(aa.total_trx)total_trx,sum(aa.total_amount)total_amount																						
from																						
(																								
	select 'mkios_evcrec_evcvas_ngrs' as wam_type,'Byu-Prepaid' as data_type,yy.msisdn,																																														
	case when (yy.source_flag in('MKIOS','NM','M','','NA','N/A','PHYV','EVDR') or yy.source_flag is null) then 'TRADITIONAL'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) in('DEALER','FISIK','OUTLET')) then 'TRADITIONAL' else 'MODERN' end as report_group,																							
	case when yy.source_flag in('URP','NU','U') and ab.channel_group is null then 'OTHERS'																							
	when (yy.source_flag in('MKIOS','NM','M','','NA','N/A') or yy.source_flag is null) and yy.upstream_name like '%ADOL%' then 'AD ONLINE' 																							
	when (yy.source_flag in('MKIOS','NM','M','','NA','N/A') or yy.source_flag is null) and yy.upstream_name not like '%ADOL%' then 'OUTLET'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'DEALER') then 'AD ONLINE'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'OUTLET') then 'OUTLET'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'FISIK') or yy.source_flag='PHYV' then 'V. FISIK'																							
	when yy.source_flag = 'EVDR' then 'E-VOUCHER'																							
	when ab.channel_group is not null and ab.report_type='OTHERS' then ab.channel_group																							
	when ab.channel_group is not null and ab.report_type<>'OTHERS' then ab.report_type																							
	ELSE 'OTHERS' end as channel_group,																																												
	count(yy.msisdn) as total_trx,sum(yy.price) as total_amount																						
	from base.mkios_evcrec_evcvas_ngrs yy left outer join (select * from sls_chnl.channel_upstreamname_senderuserid_reff where source_type='NU') ab on upper(trim(yy.upstream_name))=upper(trim(ab.id))																							
	left outer join ( select mitra_name, mitra_code from sls_chnl.channel_mitra_adol_ref where mitra_status in ('Live')) c on yy.future_string4 = c.mitra_code																							
	left outer join 																							
	(	select * from sls_chnl.channel_aggregator_partner_reff where last_update='2025-05-01') cd on upper(ab.channel_name)=upper(cd.mitra)																						
	where (yy.event_date BETWEEN '2025-12-01' and '2025-12-31') and lower(yy.transaction_status)='completed' and lower(yy.brand)='byu'																							
	group by yy.msisdn,																																													
	case when (yy.source_flag in('MKIOS','NM','M','','NA','N/A','PHYV','EVDR') or yy.source_flag is null) then 'TRADITIONAL'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) in('DEALER','FISIK','OUTLET')) then 'TRADITIONAL' else 'MODERN' end,																							
	case when yy.source_flag in('URP','NU','U') and ab.channel_group is null then 'OTHERS'																							
	when (yy.source_flag in('MKIOS','NM','M','','NA','N/A') or yy.source_flag is null) and yy.upstream_name like '%ADOL%' then 'AD ONLINE' 																							
	when (yy.source_flag in('MKIOS','NM','M','','NA','N/A') or yy.source_flag is null) and yy.upstream_name not like '%ADOL%' then 'OUTLET'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'DEALER') then 'AD ONLINE'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'OUTLET') then 'OUTLET'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'FISIK') or yy.source_flag='PHYV' then 'V. FISIK'																							
	when yy.source_flag = 'EVDR' then 'E-VOUCHER'																							
	when ab.channel_group is not null and ab.report_type='OTHERS' then ab.channel_group																							
	when ab.channel_group is not null and ab.report_type<>'OTHERS' then ab.report_type																							
	ELSE 'OTHERS' end																					
  																					
	union all 
	
	select 'mkios_evcrec_evcvas_ngrs_reject_mm' as wam_type,'Byu-Prepaid' as data_type,yy.msisdn,						
	case when (yy.source_flag in('MKIOS','NM','M','','NA','N/A','PHYV','EVDR') or yy.source_flag is null) then 'TRADITIONAL'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) in('DEALER','FISIK','OUTLET')) then 'TRADITIONAL' else 'MODERN' end,																							
	case when yy.source_flag in('URP','NU','U') and ab.channel_group is null then 'OTHERS'																							
	when (yy.source_flag in('MKIOS','NM','M','','NA','N/A') or yy.source_flag is null) and yy.upstream_name like '%ADOL%' then 'AD ONLINE' 																							
	when (yy.source_flag in('MKIOS','NM','M','','NA','N/A') or yy.source_flag is null) and yy.upstream_name not like '%ADOL%' then 'OUTLET'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'DEALER') then 'AD ONLINE'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'OUTLET') then 'OUTLET'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'FISIK') or yy.source_flag='PHYV' then 'V. FISIK'																							
	when yy.source_flag = 'EVDR' then 'E-VOUCHER'																							
	when ab.channel_group is not null and ab.report_type='OTHERS' then ab.channel_group																							
	when ab.channel_group is not null and ab.report_type<>'OTHERS' then ab.report_type																							
	ELSE 'OTHERS' end as channel_group,																																													
	count(yy.msisdn) as total_trx,sum(yy.price) as total_amount																					
	from base.mkios_evcrec_evcvas_ngrs_reject_mm yy left outer join (select * from sls_chnl.channel_upstreamname_senderuserid_reff where source_type='NU') ab on upper(trim(yy.upstream_name))=upper(trim(ab.id))																							
	left outer join ( select mitra_name, mitra_code from sls_chnl.channel_mitra_adol_ref where mitra_status in ('Live')) c on yy.future_string4 = c.mitra_code																							
	left outer join 																							
	(	select * from sls_chnl.channel_aggregator_partner_reff where last_update='2025-05-01') cd on upper(ab.channel_name)=upper(cd.mitra)																						
	where (yy.event_date between '2025-12-01'AND '2025-12-31') and lower(yy.transaction_status)='completed' and lower(yy.brand)='byu'																							
	group by yy.msisdn,																							
	case when (yy.source_flag in('MKIOS','NM','M','','NA','N/A','PHYV','EVDR') or yy.source_flag is null) then 'TRADITIONAL'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) in('DEALER','FISIK','OUTLET')) then 'TRADITIONAL' else 'MODERN' end,																							
	case when yy.source_flag in('URP','NU','U') and ab.channel_group is null then 'OTHERS'																							
	when (yy.source_flag in('MKIOS','NM','M','','NA','N/A') or yy.source_flag is null) and yy.upstream_name like '%ADOL%' then 'AD ONLINE' 																							
	when (yy.source_flag in('MKIOS','NM','M','','NA','N/A') or yy.source_flag is null) and yy.upstream_name not like '%ADOL%' then 'OUTLET'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'DEALER') then 'AD ONLINE'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'OUTLET') then 'OUTLET'																							
	when (yy.source_flag in('URP','NU','U') and ab.report_type is not null and upper(ab.report_type) = 'FISIK') or yy.source_flag='PHYV' then 'V. FISIK'																							
	when yy.source_flag = 'EVDR' then 'E-VOUCHER'																							
	when ab.channel_group is not null and ab.report_type='OTHERS' then ab.channel_group																							
	when ab.channel_group is not null and ab.report_type<>'OTHERS' then ab.report_type																							
	ELSE 'OTHERS' end
) as aa																																															
group by aa.data_type,aa.msisdn,																																													
case when aa.report_group='TRADITIONAL' then 'TERRITORY' 																								
	when aa.channel_group='DIRECT' then 'DIRECT'																							
	ELSE aa.report_group end
	)
SELECT * FROM prepaid_update
	UNION ALL 
SELECT * FROM byu_update
;