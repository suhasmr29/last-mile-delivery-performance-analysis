# Analysis: Answers and Insights

Queries are in [`delivery_analysis.sql`](../delivery_analysis.sql). Full results are in the [`results/`](../results/) folder.

On-time means the promised time is at or after the actual delivery time. An SLA breach is the opposite. Figures use 7,736 delivered orders (Jan to Jun 2025, 8 zones, 60 drivers).

---

## Q1: SLA breach percentage by zone, worst to best
**Result:** [`q1.csv`](../results/q1.csv)

Zones A (45.33%) and B (43.69%) breach about three times as often as the best zones, G (17.05%) and H (14.92%). Zones C (29.05%) and E (24.02%) sit in the middle.

---

## Q2: Driver with the most late deliveries in the last 30 days of data
**Result:** [`q2.csv`](../results/q2.csv)

Driver 8 (Kathryn Lawrence) has the most, with 14. The window is counted back from the latest order date in the data. She is also the lowest-ranked driver in her zone (Q3).

---

## Q3: Each driver's on-time rate, ranked within their zone
**Result:** [`q3.csv`](../results/q3.csv)

Zones A, B, C and E each have one or two drivers far below their peers (for example Zone B drops from 51.24% to 33.87%), while D, F and G are evenly spread. Ranks only compare drivers within a zone: the best drivers in A and B are worse than the weakest in D and F.

---

## Q4: Rolling 7-day average delivery delay (minutes)
**Result:** [`q4.csv`](../results/q4.csv)

A 7-day window over 181 daily averages with no missing dates. It smooths daily swings of about -16 to +64 minutes into a range of -13 to +22 in the first 15 days. Delay is signed, so early deliveries offset late ones (see Q8). The first six rows are partial windows.

---

## Q5: Orders where the delay is an outlier compared to the zone
**Result:** [`q5.csv`](../results/q5.csv)

`PERCENT_RANK()` within each zone flags the top and bottom 10% of delays (1,589 orders, ties at the cutoff included). In Zone A, 240 minutes late is about the 91st percentile. Percentiles fit better than mean plus standard deviation because delays split into two clusters, early and very late.

---

## Q6: Investigating a 15% month-over-month drop in Zone B
**Results:** [`q6-a.csv`](../results/q6-a.csv) (Zone B monthly), [`q6-b.csv`](../results/q6-b.csv) (all zones monthly), [`q6-c.csv`](../results/q6-c.csv) (orders per driver), [`q6-d.csv`](../results/q6-d.csv) (hour of day), [`q6-e.csv`](../results/q6-e.csv) (weekday vs weekend)

The data shows no 15% drop. Zone B stayed between about 54% and 60%, and its biggest fall was 6.52 points (11% relative) in March. Most zones also fell in March while orders per driver rose, so it is network-wide, not a Zone B issue. There is no hour-of-day pattern. Two real patterns stand out: weekends are about 10 points worse (Q10), and Zones A and B sit about 17 points below the network average of 72.82% all the time. With a stated 15% drop, the first step is to clarify whether it means percentage points or relative change.

---

## Q7: Defining "SLA breach" and why it matters
**Results:** [`q7-a.csv`](../results/q7-a.csv) (breach rate by threshold), [`q7-b.csv`](../results/q7-b.csv) (breach vs severe breach by zone)

A breach is an order delivered after its promised time. The rate stays at 27.18% for any threshold up to 15 minutes because the smallest delay in the data is 30 minutes, then falls to 18.05% beyond 120 minutes and 5.86% beyond 240. Two thirds of late orders are over 2 hours late. Zone A is worst on any lateness (45.33%) and Zone B on delays over 120 minutes (28.63%), so both a strict and a severe breach rate should be reported.

---

## Q8: Average delay vs % of orders breaching SLA
**Result:** [`q8.csv`](../results/q8.csv)

Present the % of orders breaching SLA. Average delay is only 0.1 to 0.5 minutes in every zone, while breach rates run from 14.92% to 45.33%, because early deliveries cancel out late ones. Show a severe-breach rate alongside it, since breach % treats a 31-minute and a 4-hour delay the same.

---

## Q9: Distinguishing a "driver problem" from a "zone problem"
**Results:** [`q9-a.csv`](../results/q9-a.csv) (driver vs zone average), [`q9-b.csv`](../results/q9-b.csv) (zone vs network), [`q9-c.csv`](../results/q9-c.csv) (excluding outlier drivers), [`q9-d.csv`](../results/q9-d.csv) (outlier drivers with join date)

Drivers are compared with zone peers, and zones with the network. Six drivers sit 10 or more points below their zone average: 41 (Zone A), 8 (B), 2 and 18 (C), and 48 and 16 (E). Zones C and E are driver problems, because without those drivers they sit near the healthy zones. Zones A and B are zone problems with a driver problem on top: they are 18.15 and 16.51 points below the network and their remaining drivers are weak too. Zones D, F, G and H have no outliers. Each driver works in one zone only, so the two causes cannot be fully separated. Distance, traffic and shift data would be the next requests.

---

## Q10: Why are deliveries late on weekends?
**Results:** [`q10-a.csv`](../results/q10-a.csv) (weekday vs weekend by zone), [`q10-b.csv`](../results/q10-b.csv) (promised vs actual time, severe delays), [`q10-c.csv`](../results/q10-c.csv) (drivers worse on weekends)

Weekends are 10.6 points worse on-time (65.27% vs 75.90%), in every zone, with no extra volume. The promised time is the same, but actual delivery takes about 23 minutes longer (253.4 vs 230.8) and delays over 2 hours are about 46% more common (23.24% vs 15.92%). 54 of 60 drivers do worse on weekends, so it is systemic, not a few drivers. Next steps are to request traffic, distance and weekend shift data, and meanwhile consider longer weekend promise windows.
