select
    year::int                 as year,
    commodity,
    country_iso3              as iso3,
    region,
    parent_region,
    deforestation_ha::numeric as deforestation_ha
from {{ source('raw_real', 'territorial_deforestation') }}