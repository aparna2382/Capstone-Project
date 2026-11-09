select
    country_iso,
    commodity,
    year,
    sum(batches)                                  as batches,
    sum(volume_kg)::numeric                       as volume_kg,
    sum(traceable_volume_kg)::numeric             as traceable_volume_kg,
    sum(high_risk_volume_kg)::numeric             as high_risk_volume_kg,
    sum(dds_before_customs_batches)::numeric      as dds_before_customs_batches,
    sum(high_risk_value_eur)                      as value_at_risk_eur
from {{ ref('stg_synth__kpi_by_country_commodity') }}
group by 1, 2, 3