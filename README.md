# E-commerce Returns: Root-Cause Analysis

> **Summary:** Analysed 63,387 delivered order items (2019–2026) from `thelook_ecommerce`. The return rate is **28.8%** (not the 10% a naive count suggests), and it is flat across category, brand, price, distribution centre, channel and department. The *cost* is concentrated: Outerwear & Coats and Jeans carry 24% of returned revenue at average return rates. Slow delivery (6+ days, +1.6 pp) is the one lead. Recommendation: add return-reason codes and prioritise prevention by value. See [the memo](memo/business_case.md).

An end-to-end business analysis project on Google's public `thelook_ecommerce` dataset:
SQL investigation in BigQuery → automated Excel reporting workbook (VBA + Power Query) → Power BI KPI dashboard → one-page business case.

**Business question:** Which product categories, channels or fulfilment paths drive returns, and what would it be worth to fix the biggest driver?

## Screenshots

**Weekly report** (built by `vba/WeeklyReport.bas`)

![Weekly returns report](screenshots/weekly_report.png)

**Lookup sheet** (SUMIFS, XLOOKUP and INDEX/MATCH giving the same answer)

![Lookup sheet](screenshots/lookup.png)

**Pivot:** return rate by category and month, with a colour scale: [screenshots/pivot.png](screenshots/pivot.png)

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
  business_case.md            one-page narrative: problem, root cause, recommendation, impact, risks
screenshots/
  (workbook and dashboard screenshots for GitHub)
```

## How to run

**BigQuery.** Paste each file into a new query tab and run it. Every query reads from
`bigquery-public-data.thelook_ecommerce`, so you need no data of your own. The sandbox gives
you 1 TB of free query processing a month; these queries use a tiny fraction of that.
`03_root_cause_drilldown.sql` starts with `DECLARE target_category`: set it to the worst
category you found in `02` before running. The BigQuery UI shows each statement's result
separately in the results pane.

**Export.** After running `04`, use *Save results → CSV (local file)* and save it as
`excel/weekly_kpis.csv`.

**Excel workbook setup** (what `WeeklyReport.bas` expects):
1. Sheet `Data`: *Data → Get Data → From Text/CSV* → `weekly_kpis.csv` → *Transform Data*. Set
   `week_start` to Date, counts to Whole Number, money columns to Decimal. *Close & Load* as a
   table, then rename the table to `weekly_kpis` (Table Design → Table Name).
2. In *Queries & Connections → Properties*, untick **Enable background refresh**, so the macro
   waits for the refresh to finish.
3. Sheet `Pivot`: pivot table on `weekly_kpis`, rows = `category`, columns = `week_start`
   (grouped), values = sum of `items_returned` / sum of `items_delivered`.
4. Import `vba/WeeklyReport.bas`, save as `returns_report.xlsm`, run `BuildWeeklyReport`. It
   creates the `Report` sheet if it does not exist, and saves the PDF next to the workbook.

The macro uses no Windows-only libraries, so it runs in Excel for Mac too.

**Power BI.** *Get Data → Text/CSV* → `weekly_kpis.csv`. Build the measures from
`dashboard/metric_definitions.md` (DAX is given there). Power BI Desktop is Windows-only; on a
Mac, use a Windows VM or the Power BI web service.

## A note on the data

`thelook_ecommerce` is synthetic data, generated by Google and refreshed daily, so re-running the
queries gives slightly different numbers; the memo records when mine were run. Synthetic data can
produce return rates that are fairly flat across segments, and that is what I found: no segment
differs meaningfully from the average (the z-scores in `sql/02` and `sql/03` separate real gaps from
noise), so the fix is process-wide, not targeted.
