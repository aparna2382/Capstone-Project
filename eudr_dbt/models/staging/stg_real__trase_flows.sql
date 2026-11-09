select
    year::int                as year,
    commodity,
    origin_iso3,
    origin_region,
    source_unit,
    trader,
    destination_iso3,
    volume::numeric          as volume_t,
    is_unknown_source,
    is_eu,
    eu_volume::numeric       as eu_volume_t,
    unknown_volume::numeric  as unknown_volume_t
from {{ source('raw_real', 'trase_flows') }}