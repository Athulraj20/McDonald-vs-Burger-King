# India QSR Insights

**McDonald’s West & South India vs Burger King India**  
Portfolio project · Databricks SQL · Power BI · TypeScript

How do these two restaurant operators compare on sales, store footprint, and reported customer response? This project compares Westlife Foodworld’s McDonald’s operations in West and South India with Restaurant Brands Asia’s Burger King operations in India.

## Key findings

| Q4 FY26 metric | McDonald’s West & South India | Burger King India |
| --- | ---: | ---: |
| Quarterly sales | ₹655.36 crore | ₹573.50 crore |
| Quarter-end restaurants | 478 | 581 |
| Quarterly sales per quarter-end restaurant | ₹1.37 crore | ₹0.99 crore |
| Same-store sales growth | +1.5% | +6.3% |
| Net change in restaurant count since Q4 FY25 | +40 | +68 |

McDonald’s reported higher quarterly sales and sales per restaurant in the markets covered. Burger King operated more restaurants, added more locations on a net basis over the observed year, and reported higher same-store sales growth in Q4 FY26.

## Dashboard design

| Page | What it shows |
| --- | --- |
| **Overview** | Project scope and an animated introduction to the two brands |
| **Performance** | Quarterly sales and restaurant counts, same-store sales growth, sales per restaurant, sales and store-count rankings, and the distribution of quarter-end restaurant counts |
| **Offers & Response** | Seven campaign disclosures, filterable by brand and disclosure quarter, with reported offer prices and response measures |
Data and workflow

1. **Collect** quarterly earnings and campaign disclosures from Westlife Foodworld and Restaurant Brands Asia. The original filing URLs are preserved in the raw CSVs.
2. **Clean in Databricks SQL.** Read the files from a Unity Catalog volume, standardize fiscal-quarter labels, parse numeric fields, and convert sales from INR million to INR crore.
3. **Prepare reporting tables.** Derive quarter-end dates and sales per quarter-end restaurant. Keep campaign records at the disclosure level, including the original response text and result units.
4. **Visualize in Power BI.** Use animated custom visuals, quarter and brand filters, and consistent formatting for both brands.

| File | Contents |
| --- | --- |
| [Databricks SQL] | Cleaning and reporting queries |
| [Raw quarterly operations]| Original quarterly values and source URLs |
| [Raw campaign disclosures] | Original offers, reported outcomes, and source URLs |
| [Quarterly dashboard data] | 10 brand-quarter records across five quarters, Q4 FY25 through Q4 FY26 |
| [Campaign disclosures] | Seven disclosure records from Q3 FY26 and Q2 FY27 |
