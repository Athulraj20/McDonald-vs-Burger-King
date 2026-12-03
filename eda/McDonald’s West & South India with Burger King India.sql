CREATE TABLE IF NOT EXISTS workspace.default.quarterly_operations_raw
USING DELTA AS
SELECT *
FROM read_files(
    '/Volumes/workspace/default/trial/quarterly_operations_raw.csv',
    format => 'csv',
    header => true,
    inferColumnTypes => false
);

FROM workspace.default.quarterly_operations_raw;

select count(*) as num_records
from workspace.default.quarterly_operations_raw;



CREATE TABLE IF NOT EXISTS workspace.default.campaign_disclosures_raw
USING DELTA AS
SELECT *
FROM read_files(
    '/Volumes/workspace/default/trial/campaign_disclosures_raw.csv',
    format => 'csv',
    header => true,
    inferColumnTypes => false
);


CREATE OR REPLACE VIEW workspace.default.campaign_disclosures_clean AS
SELECT
    TRIM(operator) AS operator,
    TRIM(brand) AS brand,
    TRIM(market_scope) AS market_scope,

    REGEXP_REPLACE(
        UPPER(TRIM(disclosure_period_raw)),
        ' *FY *',
        ' FY'
    ) AS disclosure_quarter,

    TRIM(initiative) AS initiative,
    NULLIF(TRIM(price_raw), '') AS advertised_offer,
    NULLIF(TRIM(reported_response), '') AS reported_response,
    NULLIF(TRIM(result_raw), '') AS result_raw,

    TRY_CAST(
        NULLIF(REGEXP_EXTRACT(TRIM(result_raw), '^[0-9]+([.][0-9]+)?', 0), '')
        AS DECIMAL(10, 2)
    ) AS result_value,

    NULLIF(TRIM(result_unit), '') AS result_unit,
    TRIM(source_url) AS source_url
    FROM workspace.default.campaign_disclosures_raw;


    SELECT
    COUNT(*) AS num_records,
    COUNT(result_value) AS num_numeric_results,
    COUNT(*) - COUNT(result_value) AS num_without_numeric_result
FROM workspace.default.campaign_disclosures_clean;




CREATE TABLE IF NOT EXISTS workspace.default.quarterly_operations_clean
USING DELTA AS
SELECT
    TRIM(operator) AS operator,
    TRIM(brand) AS brand,
    TRIM(market_scope) AS market_scope,
    REGEXP_REPLACE(UPPER(TRIM(period_raw)), ' *FY *', ' FY')
        AS fiscal_quarter,
    TRY_CAST(REPLACE(TRIM(sales_raw), ',', '') AS DECIMAL(18, 2)) / 10
        AS sales_inr_crore,
    TRY_CAST(REPLACE(TRIM(restaurant_count_raw), ',', '') AS INT)
        AS restaurant_count,
    TRY_CAST(REPLACE(TRIM(same_store_sales_growth_raw), '%', '')
        AS DECIMAL(6, 2)) AS same_store_sales_growth_pct,
    TRY_CAST(REGEXP_REPLACE(TRIM(digital_sales_share_raw), '[~+%]', '')
        AS DECIMAL(6, 2)) AS digital_sales_share_pct,
    digital_sales_share_raw,
    NULLIF(TRIM(channel_raw), '') AS channel,
    TRY_CAST(REPLACE(TRIM(channel_share_raw), '%', '')
        AS DECIMAL(6, 2)) AS channel_share_pct,
    sales_source,
    operating_source
FROM read_files(
    '/Volumes/workspace/default/trial/quarterly_operations_raw.csv',
    format => 'csv',
    header => true,
    inferColumnTypes => false
);


SELECT
    COUNT(*) AS num_records,
    COUNT(*) - COUNT(sales_inr_crore) AS missing_sales,
    COUNT(*) - COUNT(restaurant_count) AS missing_restaurant_counts
FROM workspace.default.quarterly_operations_clean;
SELECT
    c.brand,
    c.market_scope,
    c.disclosure_quarter,
    c.initiative,
    c.advertised_offer,
    c.reported_response,
    c.result_raw,
    c.result_unit,
    q.sales_inr_crore AS quarter_sales_inr_crore,
    q.same_store_sales_growth_pct,
    c.source_url
from workspace.default.campaign_disclosures_clean AS c
left join workspace.default.quarterly_operations_clean AS q
on c.operator = q.operator
and c.market_scope = q.market_scope
and c.disclosure_quarter = q.fiscal_quarter
order by c.brand, c.disclosure_quarter, c.initiative;


WITH quarters AS (
    SELECT
        *,
        CAST(RIGHT(fiscal_quarter, 2) AS INT) AS fiscal_year,
        CAST(SUBSTRING(fiscal_quarter, 2, 1) AS INT) AS quarter_number
    FROM workspace.default.quarterly_operations_clean
)
SELECT
    cur.brand,
    cur.market_scope,
    cur.fiscal_quarter,
    prev.sales_inr_crore AS prior_year_sales_inr_crore,
    cur.sales_inr_crore AS current_sales_inr_crore,
    ROUND(
        100 * (cur.sales_inr_crore - prev.sales_inr_crore)
            / NULLIF(prev.sales_inr_crore, 0),
        2
    ) AS sales_yoy_pct,
    cur.restaurant_count - prev.restaurant_count AS net_store_change_yoy,
    cur.same_store_sales_growth_pct
FROM quarters AS cur
JOIN quarters AS prev
    ON  cur.operator = prev.operator
    AND cur.market_scope = prev.market_scope
    AND cur.quarter_number = prev.quarter_number
    AND cur.fiscal_year = prev.fiscal_year + 1
ORDER BY cur.brand;



select
    fiscal_quarter,
    brand,
    market_scope,
    ROUND(sales_inr_crore, 2) AS sales_inr_crore,
    restaurant_count,
    ROUND(
        sales_inr_crore / NULLIF(restaurant_count, 0),
        2
    ) AS sales_per_restaurant_inr_crore
FROM workspace.default.quarterly_operations_clean
ORDER BY
    CAST(RIGHT(fiscal_quarter, 2) AS INT),
    CAST(SUBSTRING(fiscal_quarter, 2, 1) AS INT),
    brand;





  CREATE OR REPLACE VIEW workspace.default.quarterly_dashboard AS
WITH quarters AS (
    SELECT
        *,
        2000 + CAST(RIGHT(fiscal_quarter, 2) AS INT) AS fiscal_year,
        CAST(SUBSTRING(fiscal_quarter, 2, 1) AS INT) AS quarter_number
    FROM workspace.default.quarterly_operations_clean
)
SELECT
    operator,
    brand,
    market_scope,
    fiscal_quarter,
    LAST_DAY(
        MAKE_DATE(
            CASE WHEN quarter_number = 4 THEN fiscal_year
                 ELSE fiscal_year - 1 END,
            CASE quarter_number
                WHEN 1 THEN 6
                WHEN 2 THEN 9
                WHEN 3 THEN 12
                WHEN 4 THEN 3
            END,
            1
        )
    ) AS quarter_end_date,
    sales_inr_crore,
    restaurant_count,
    same_store_sales_growth_pct,
    ROUND(
        sales_inr_crore / NULLIF(restaurant_count, 0),
        2
    ) AS sales_per_restaurant_inr_crore
FROM quarters;


select * 
from workspace.default.quarterly_dashboard
order by quarter_end_date, operator;


select * 
from workspace.default.quarterly_dashboard
order by quarter_end_date, brand;


select *
from workspace.default.campaign_disclosures_clean
order by brand, disclosure_quarter, initiative;
