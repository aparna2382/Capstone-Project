select
    origin_iso3          as country_iso,
    commodity,
    year,
    origin_region        as region,
    sum(volume_t)        as volume_t,
    sum(eu_volume_t)     as eu_volume_t
from {{ ref('stg_real__trase_flows') }}
group by 1, 2, 3, 4