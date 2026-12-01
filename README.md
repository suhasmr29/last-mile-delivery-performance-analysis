# Last Mile Delivery Performance Analysis (MySQL + Excel)

Analysis of last-mile delivery performance using 10 business questions in MySQL and an Excel dashboard with KPIs, charts and slicers.

![Last-Mile Delivery Dashboard](dashboard_preview.png)

---

## Overview

The goal is to understand where deliveries breach their SLA, which zones and drivers need attention, and how delivery delays change over time. The data covers Jan to Jun 2025, with 8 zones and 60 drivers.

| Metric | Value |
|---|---|
| Total orders | 8,000 |
| SLA breach % | 27.18% |
| On-time rate | 72.82% |
| Average delay | 11.75 min |

---

## Tools Used

- MySQL 8.0 and MySQL Workbench (joins, CTEs, window functions)
- Excel (pivot tables, slicers, charts)

---

## Data

Three tables in the `delivery_analytics` schema, available in the [`data/`](data) folder:

- `orders`: order times, promised and actual delivery times, zone
- `zones`: zone names
- `drivers`: driver details

> **Note:** All data in this project is synthetic and created for learning purposes. It contains no real or sensitive information.

---

## Business Questions

| # | Question |
|---|---|
| Q1 | SLA breach % for each zone, from worst to best |
| Q2 | Driver with the most late deliveries in the last 30 days |
| Q3 | Each driver's on-time rate, ranked within their zone (window function) |
| Q4 | Rolling 7-day average delivery delay in minutes |
| Q5 | Orders with outlier delays compared to the zone average |
| Q6 | Steps to investigate a 15% month-over-month drop in Zone B's on-time rate |
| Q7 | How to define "SLA breach" and why the definition matters |
| Q8 | Average delivery delay vs % of orders breaching SLA: which to present to leadership |
| Q9 | Driver problem vs zone problem |
| Q10 | Why deliveries are late on weekends |

Some questions have several parts (for example Q6-a to Q6-e), and each part is saved as its own result file.

All queries are in [`delivery_analysis.sql`](delivery_analysis.sql). Answers and insights are in [`docs/analysis.md`](docs/analysis.md). Exported results are in [`results/`](results).

---

## Key Insights

- **Zones:** Zone A and Zone B have the highest SLA breach rates (about 45%), while the other zones range from about 16% to 30%.
- **Zone B trend:** Its on-time rate moves between about 54% and 60% from month to month, and no monthly drop reaches 15%.
- **Delays over time:** The rolling 7-day average delay swings between roughly 0 and 25 minutes, with a peak around early April.
- **Drivers:** A small group of drivers accounts for the most late deliveries, led by Kathryn Lawrence and Wendy Lawson.

---

## Dashboard

The Excel dashboard includes 4 KPI cards (total orders, SLA breach %, average delay, on-time rate) and 3 charts: SLA breach % by zone, top 10 drivers by late deliveries, and a rolling 7-day average delay. Slicers filter by zone and period ([delivery_dashboard.xlsx](delivery_dashboard.xlsx)).

---

## Repository Structure

```
├── README.md
├── delivery_analysis.sql
├── delivery_dashboard.xlsx
├── dashboard_preview.png
├── data/
├── results/
└── docs/
    └── analysis.md
```

---

## How to Run

1. Create the schema: `CREATE SCHEMA delivery_analytics;`
2. Import the CSV files from `data/` as tables `orders`, `zones` and `drivers`.
3. Open `delivery_analysis.sql` and run the queries.
4. Open `delivery_dashboard.xlsx` in Excel to explore the dashboard.

---

## Author

**Suhas M R** · [GitHub](https://github.com/suhasmr29)
