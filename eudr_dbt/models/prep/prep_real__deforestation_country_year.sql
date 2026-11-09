select
    iso3                       as country_iso,
    commodity,
    year,
    sum(deforestation_ha)      as deforestation_ha
from {{ ref('stg_real__territorial_deforestation') }}
group by 1, 2, 3