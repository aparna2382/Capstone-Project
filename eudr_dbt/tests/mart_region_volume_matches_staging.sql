select 1
from (
    select
        (select sum(volume_t) from {{ ref('mart_flows_region_year') }})  as mart_total,
        (select sum(volume_t) from {{ ref('stg_real__trase_flows') }})   as stg_total
) x
where abs(mart_total - stg_total) > 0.01