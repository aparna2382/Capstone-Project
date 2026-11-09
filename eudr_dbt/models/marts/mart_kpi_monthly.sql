select
    year_month,
    year,
    country_iso,
    commodity,
    batches,
    volume_kg,
    value_eur,
    traceable_volume_kg,
    high_risk_volume_kg,
    dds_before_customs_batches,
    high_risk_value_eur                                          as value_at_risk_eur,
    traceable_volume_kg::numeric / nullif(volume_kg, 0)          as plot_traceability,
    high_risk_volume_kg::numeric / nullif(volume_kg, 0)          as high_risk_volume_share,
    dds_before_customs_batches::numeric / nullif(batches, 0)     as dds_before_customs_rate
from {{ ref('stg_synth__kpi_by_country_commodity') }}