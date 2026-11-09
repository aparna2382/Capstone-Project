select
    f.country_iso,
    f.commodity,
    f.year,
    f.region,
    d.parent_region,
    f.volume_t,
    f.eu_volume_t / nullif(f.volume_t, 0)   as eu_share,
    d.deforestation_ha,
    (d.region is not null)                   as is_mapped_region
from {{ ref('prep_real__flows_region_year') }} f
left join {{ ref('stg_real__territorial_deforestation') }} d
    on  d.iso3       = f.country_iso
    and d.commodity  = f.commodity
    and d.year       = f.year
    and d.region     = f.region