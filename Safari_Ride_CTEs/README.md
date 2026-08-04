# SafariRide CTE Practice

SQL practice project built around a ride-hailing company, **SafariRide**. The exercises focus on Common Table Expressions (CTEs)   from single CTEs with filters, through `CASE WHEN` labeling, chained CTEs, correlated subqueries, and a window function preview  using a three-table schema (`drivers`, `riders`, `trips`).

## Folder Structure

```
.
├── Table Creation/            -- schema + table setup for the safari.* tables
├── safari_practice_questions/ -- the practice question set (Word doc)
├── Solutions/                 -- worked SQL solutions to every question
└── README.md                  -- this file
```

## Schema Overview

Three tables under the `safari` schema:

| Table | Purpose | Key columns used across exercises |
|---|---|---|
| `safari.drivers` | One row per driver | `driver_id`, `driver_name`, `car_model`, `status` (Active/Inactive) |
| `safari.riders` | One row per rider | `rider_id`, `rider_name`, `city`, `membership_tier` (e.g. Premium) |
| `safari.trips` | One row per trip | `trip_id`, `driver_id`, `rider_id`, `fare`, `distance_km`, `rider_rating` (1–5), `payment_method`, `trip_date` |

`trips` is the fact table; `drivers` and `riders` are the dimension tables it joins back to.

## How to Run

1. Run the scripts in **`Table Creation/`** first to build the `safari` schema and load the three tables.
2. Set the search path so unqualified table names resolve correctly:
   ```sql
   set search_path to safari;
   ```
3. Run any block from **`Solutions/Solutions.sql`**   each question's solution is self-contained and can be run independently.

## Question Index

### Section A : Single CTE Fundamentals

| # | Question | Concept |
|---|---|---|
| A1 | Busy Drivers - drivers with 5+ trips, most to fewest | `GROUP BY` + `COUNT` in a CTE, filter in outer query |
| A2 | Big Spenders - riders who've spent over 3,000 total | Aggregate join, `WHERE` filter on a joined aggregate |
| A3 | Above-Average Earners - drivers whose avg fare beats the overall avg | Scalar subquery as a comparison threshold |
| A4 | Popular Payment Methods - methods used 12+ times | `GROUP BY` on a non-key column |
| A5 | Top 3 Busiest Drivers | `ORDER BY` + `LIMIT`, tie-breaking with a second sort column |
| A6 | Riders Who Need a Check-In Call - riders with fewer than 2 trips, including zero | `LEFT JOIN` to preserve riders with no trips |

### Section B : CTEs Joined to Dimension Tables

| # | Question | Concept |
|---|---|---|
| B1 | Active Driver Leaderboard | CTE + `INNER JOIN` + status filter |
| B2 | Rating Breakdown - label trips Poor/Good/Excellent | `CASE WHEN` inside a CTE, then `GROUP BY` the label |
| B3 | Premium Rider Fares - avg fare for Premium members only | CTE + join + membership filter |
| B4 | Inactive Driver's History - trip counts including drivers with none | `LEFT JOIN` + `COALESCE` to show `0` instead of `NULL` |
| B5 | Early vs. Late Month Trips | `CASE WHEN` on `EXTRACT(DAY FROM trip_date)` |
| B6 | Nairobi Riders, Ranked by spend | `LEFT JOIN` + `COALESCE`, city filter, sort on the coalesced value |

### Section C : Challenge: Chained CTEs, Subqueries & Window Functions

| # | Question | Concept |
|---|---|---|
| C1 | Underperforming Drivers - 4+ trips AND avg rating < 3.0 | Two **chained** CTEs (stats - filter), multi-condition `WHERE` |
| C2 | Above-Average Spenders | Same question solved two ways: a **correlated subquery** and a **CTE rewrite**, compared for maintainability |
| C3 | Riders Who Pay More Per Trip Than Average | Rider-level CTE vs. trip-level overall average - a deliberate distinction |
| C4 | Top 3 Riders (Window Function Preview) | `RANK() OVER (ORDER BY ... DESC)`, filtered in the **outer** query |
| C5 | Best Rating Among the Busiest Drivers | Two chained CTEs; second CTE filters against an aggregate computed from the first |
| C6 | Design Your Own - Revenue per Kilometre | Two chained CTEs; custom business question combining a derived ratio with a minimum-sample-size filter |

## Concepts Practiced

- **Basic CTEs** - isolating an aggregation step (`COUNT`, `SUM`, `AVG`) before filtering or joining
- **Chained CTEs** - a second CTE built on top of a first, used for two-stage logic (compute - filter, or compute -rank)
- **`CASE WHEN` labeling** - bucketing continuous values (ratings, day-of-month) into named categories inside a CTE
- **Join type choice** - `INNER JOIN` when only matching rows matter vs. `LEFT JOIN` + `COALESCE` when rows with no match (zero trips) must still appear
- **Correlated vs. uncorrelated subqueries** - a subquery that depends on the outer row's value (`WHERE t.rider_id = r.rider_id`) vs. one that computes a single independent scalar (`SELECT AVG(fare) FROM trips`)
- **Window functions** - `RANK() OVER (ORDER BY ...)`, and why the filter on a window function's output has to sit in the outer query, not the same `SELECT` that defines it
- **Aggregate-of-aggregates** - the distinction between averaging raw rows (e.g. `AVG(fare)` across all trips) and averaging a per-entity total (e.g. `AVG` of each rider's `SUM(fare)`) - these produce different numbers and answer different questions
- **NULL handling** - `COALESCE` to turn missing matches into `0`, and being aware that `ORDER BY ... DESC` sorts `NULL`s *first* by default unless handled explicitly

## Notes 

- **`GROUP BY` inside a CTE that isn't meant to aggregate** silently collapses rows - only add it when you actually want fewer rows out than in.
- **A `WHERE` clause can't filter on a window function computed in the same `SELECT`** - that's exactly why C4 and C5 need the filter one level up, in the query built on top of the CTE.
- **`NULL` in a `CASE WHEN`** - comparisons like `NULL BETWEEN 1 AND 5` are neither true nor false, they're unknown, so unhandled `NULL`s fall through to `ELSE` (or vanish from the labels entirely if there's no `ELSE`). Worth an explicit `WHEN col IS NULL THEN ...` branch if nulls are possible.
- **"Average across trips" ,  "average of per-rider averages"** - the denominator changes the answer (C3 vs. C2's two approaches), so it's worth being explicit about which one a question is actually asking for.
- **Division by zero** - any ratio built from summed columns (like C6's revenue-per-km) should guard the denominator with `NULLIF(column, 0)` if a zero total is plausible.
