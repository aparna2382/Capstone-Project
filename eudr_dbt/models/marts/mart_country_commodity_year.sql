select
    f.country_iso,
    f.commodity,
    f.year,

    -- real (Trase)
    f.volume_t,
    f.eu_volume_t / nullif(f.volume_t, 0)        as eu_share,
    f.unknown_volume_t / nullif(f.volume_t, 0)   as unknown_origin_share,
    d.deforestation_ha,

    -- synthetic (company scenario)
    s.batches,
    s.traceable_volume_kg / nullif(s.volume_kg, 0)       as plot_traceability,
    s.high_risk_volume_kg / nullif(s.volume_kg, 0)       as high_risk_volume_share,
    s.dds_before_customs_batches / nullif(s.batches, 0)  as dds_before_customs_rate,
    s.value_at_risk_eur
from {{ ref('prep_real__flows_country_year') }} f
left join {{ ref('prep_real__deforestation_country_year') }} d
    using (country_iso, commodity, year)
left join {{ ref('prep_synth__kpi_country_year') }} s
    using (country_iso, commodity, year)