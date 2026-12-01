# E-commerce Returns: Root-Cause Analysis

> **Summary:** Analysed 63,387 delivered order items (2019–2026) from `thelook_ecommerce`. The return rate is **28.8%** (not the 10% a naive count suggests), and it is flat across category, brand, price, distribution centre, channel and department. The *cost* is concentrated: Outerwear & Coats and Jeans carry 24% of returned revenue at average return rates. Slow delivery (6+ days, +1.6 pp) is the one lead. Recommendation: add return-reason codes and prioritise prevention by value. 

An end-to-end business analysis project on Google's public `thelook_ecommerce` dataset:
SQL investigation in BigQuery → automated Excel reporting workbook (VBA + Power Query) → Power BI KPI dashboard → one-page business case.

 Which product categories, channels or fulfilment paths drive returns, and what would it be worth to fix the biggest driver?

## Screenshots

**Lookup sheet** (SUMIFS, XLOOKUP and INDEX/MATCH giving the same answer)

![Lookup sheet](screenshots/lookup.png)


## Extension: Oracle SQL, Spotfire and Denodo

To work with the tools an enterprise analytics team uses, I ported part of the analysis off BigQuery:

- **Oracle SQL** ([`extensions/oracle/`](extensions/oracle/)): exported a ~3,000-row sample from BigQuery
  (`00_export_from_bigquery.sql`), turned it into INSERT scripts (`csv_to_inserts.py`), loaded it into
  Oracle Live SQL (`01_schema.sql`) and re-ran the return-rate and weekly KPI queries
  (`02_return_rate_overview.sql`, `03_weekly_kpis.sql`). The header of each file lists the BigQuery-to-Oracle
  changes, e.g. `DATE_TRUNC(..., WEEK(MONDAY))` becomes `TRUNC(x, 'IW')`, and Oracle cannot `GROUP BY` a
  SELECT alias.
- **Spotfire:** rebuilt the returns KPI dashboard (return rate by week, returned revenue by category,
  category filter, overall return-rate KPI).
- **Denodo** ([`extensions/denodo/`](extensions/denodo/)): data virtualization. A CSV file source and a MySQL
  source (running in Docker, `docker-compose.yml`) are joined in one derived view without copying the data,
  then queried for return rate by distribution centre (`denodo_delivered_items.vql`).

## Structure

```
sql/
  01_explore.sql              get to know the tables (row counts, date range, statuses)
  02_return_rate_overview.sql return rate by category, department, distribution centre, channel
  03_root_cause_drilldown.sql drill into the worst segment (brand, price band, traffic source, delivery time)
  04_weekly_kpis.sql          weekly KPI table -> export to CSV for Excel and Power BI
excel/
  (your workbook goes here: returns_report.xlsm, plus weekly_kpis.csv)
vba/
  WeeklyReport.bas            macro: refresh data, build the weekly report sheet, export PDF
dashboard/
  metric_definitions.md       one line per KPI: definition, formula, why it matters
memo/
  business_case_1page.pdf     one-page memo: problem, root cause, recommendation, impact, risks
  business_case_1page.md      same memo as Markdown
  business_case.md            full memo with evidence log and definitions
screenshots/
  (workbook and dashboard screenshots for GitHub)
```



