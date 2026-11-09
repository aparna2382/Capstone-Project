select country_iso, commodity, year, count(*) as n
from {{ ref('mart_country_commodity_year') }}
group by 1, 2, 3
having count(*) > 1