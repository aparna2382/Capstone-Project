select
    year_month,
    left(year_month, 4)::int as year,
    country_iso,
    commodity,
    batches,
    volume_kg,
    value_eur,
    traceable_volume_kg,
    dds_before_customs_batches,
    high_risk_volume_kg,
    high_risk_value_eur
from {{ source('raw_synth', 'kpi_monthly_by_country_commodity') }}