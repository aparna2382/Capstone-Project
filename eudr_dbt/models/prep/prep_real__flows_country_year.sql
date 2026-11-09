select
    origin_iso3                as country_iso,
    commodity,
    year,
    sum(volume_t)              as volume_t,
    sum(eu_volume_t)           as eu_volume_t,
    sum(unknown_volume_t)      as unknown_volume_t
from {{ ref('stg_real__trase_flows') }}
group by 1, 2, 3