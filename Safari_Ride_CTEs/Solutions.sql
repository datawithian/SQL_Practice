set search_path to safari;

select * from safari.trips;
select * from safari.riders;
select * from safari.drivers;

-- section A 
--  A1 Busy drivers 
-- Write a CTE that counts each driver's total trips. Show only drivers with 5 or more trips, ordered from most to fewest.

with drivers_total_trips as (
  select driver_id, count(driver_id) as total_trips 
  from safari.trips 
  group by driver_id
)
select d.driver_id, d.driver_name, t.total_trips 
from safari.drivers d 
join drivers_total_trips t on d.driver_id = t.driver_id 
where t.total_trips >= 5
order by t.total_trips desc;

-- A2 Big Spenders 
-- Write a CTE that calculates each rider's total spend across all their trips. Show only riders who have spent more than 3,000 in total, ordered highest spend first.
  
with rider_spending as (
   select r.rider_id, r.rider_name, sum(t.fare) as total_spend 
   from safari.riders r
   join safari.trips t on r.rider_id = t.rider_id 
   group by r.rider_id, r.rider_name
)
select 
    rider_id,
    rider_name,
    total_spend
from rider_spending 
where total_spend > 3000
order by total_spend desc;

-- A3 Above average Earners 
-- Write a CTE that calculates each driver's average fare per trip. Show only drivers whose average fare is above the overall average fare across ALL trips, ordered highest average first.
with driver_average as (
   select driver_id, round(avg(fare),2) as avg_fare 
   from safari.trips
   group by driver_id
)
select driver_id, avg_fare 
from driver_average
where avg_fare > ( select round(avg(fare),2) from safari.trips)
order by avg_fare desc;

-- A4 popular payment method 
-- Write a CTE that counts trips per payment_method. Show only payment methods used in more than 12 trips, ordered most used first.
with trip_payment_method as (
   select payment_method, count(trip_id) as trips_per_method
   from safari.trips 
   group by payment_method
)
select * 
from trip_payment_method 
where trips_per_method > 12
order by trips_per_method desc;

-- A5 Top 3 busiest drivers 
-- Write a CTE that counts each driver's total trips, then use ORDER BY and LIMIT on the outer query to show only the top 3 busiest drivers. (Tip: add a second ORDER BY column to break ties consistently.)
with driver_trips_count as (
   select driver_id, count(trip_id) as total_trips 
   from safari.trips 
   group by driver_id 
)
select
    d.driver_id,
    d.driver_name,
    dtc.total_trips 
from safari.drivers d
join driver_trips_count dtc on d.driver_id = dtc.driver_id 
order by dtc.total_trips desc, d.driver_id asc
limit 3;

-- A6. Riders Who Need a Check-In Call
-- Write a CTE that counts each rider's trips - including riders with ZERO trips (think about which JOIN type keeps rows with no match). Show only riders with fewer than 2 trips.
with rider_trip_count as (
   select r.rider_id, count(t.trip_id) as total_trips 
   from safari.riders r
   left join safari.trips t on r.rider_id = t.rider_id
   group by r.rider_id
)
select * 
from rider_trip_count 
where total_trips < 2;

-- Section B 
-- B1 Active Driver LeaderBoard
-- Write a CTE that computes each driver's total revenue, then JOIN it to the drivers table so you can filter to only status = 'Active' drivers. Show driver_name, car_model, and total_revenue, ordered highest revenue first.

with driver_total_revenue as (
   select driver_id, sum(fare) as total_revenue 
   from safari.trips
   group by driver_id
) 
select 
    d.driver_name,
    d.car_model,
    dtr.total_revenue
from safari.drivers d
join driver_total_revenue dtr 
on d.driver_id = dtr.driver_id 
where status = 'Active'
order by dtr.total_revenue;

-- B2 Rating breakdown
-- Write a CTE with a CASE WHEN that labels each trip's rider_rating as 'Poor' (1–2), 'Good' (3), or 'Excellent' (4–5). Then count how many trips fall into each label, ordered most common first.

with rider_rating_label as (
   select 
       rider_id,
       rider_rating,
       case 
       	 when rider_rating between 4 and 5 then 'Excellent'
       	 when rider_rating = 3 then  'Good'
       	 when rider_rating between 1 and 2 then 'Poor'
       	 else 'Unrated'
       end as rating_label
    from safari.trips
)
select 
    rating_label,
    count(rating_label) as label_count
from rider_rating_label 
group by  rating_label
order by label_count desc;

-- B3. Premium Rider Fares
-- Write a CTE that computes each rider's average fare per trip, then JOIN it to riders and filter to only membership_tier = 'Premium'. Show rider_name, membership_tier, and avg_fare, ordered highest first.
with rider_average_fare as (
   select rider_id, round(avg(fare),2) as avg_fare_per_trip 
   from safari.trips 
   group by rider_id 
)
select 
	r.rider_name,
	r.membership_tier,
	raf.avg_fare_per_trip
from safari.riders r 
join rider_average_fare raf 
on r.rider_id = raf.rider_id 
where r.membership_tier = 'Premium'
order by raf.avg_fare_per_trip desc;

-- B4. The Inactive Driver's History
-- Write a CTE that counts total trips per driver, then JOIN it to drivers filtering to status = 'Inactive'. Show driver_name and total_trips - even inactive drivers have trip history worth checking.
   
with driver_trips as (
   select driver_id, count(*) as total_trips
   from safari.trips 
   group by driver_id 
)
select 
	d.driver_name,
	coalesce(dt.total_trips, 0) as total_trips
from safari.drivers d
left join driver_trips dt 
on d.driver_id = dt.driver_id 
where d.status = 'Inactive';

-- B5. Early vs. Late Month Trips
-- Write a CTE with a CASE WHEN that labels each trip as 'Early (1-15)' or 'Late (16-31)' based on the day-of-month in trip_date. Then show trip count and total fare for each label, ordered most trips first.
-- Hint: EXTRACT(DAY FROM trip_date) gets you the day-of-month as a number.

with trip_day_label as (
   select
      trip_id,
      fare,
      case 
      	when extract (day from trip_date) between 1 and 15 then 'Early'
      	when extract (day from trip_date) between 16 and 31 then 'Late'
      end as day_label    
   from safari.trips
)
select 
	day_label,
	count(day_label) as trip_count,
	sum(fare) as total_fare 
from trip_day_label 
group by day_label 
order by trip_count desc;

-- B6. Nairobi Riders, Ranked
-- Write a CTE that computes each rider's total spend, then JOIN it to riders filtering to city = 'Nairobi'. Order by total spend, highest first.
   with rider_total_spend as (
      select rider_id, sum(fare) as total_spend 
      from safari.trips 
      group by rider_id 
)
select 
	r.rider_name,
	coalesce (rts.total_spend, 0) as total_spend,
	r.city 
from safari.riders r
left join rider_total_spend rts 
on r.rider_id = rts.rider_id 
where r.city = 'Nairobi'
order by coalesce(rts.total_spend, 0) desc;

-- Section C Challenge
-- C1. Underperforming Drivers
-- Write two chained CTEs: the first computes each driver's total_trips and average rider_rating. The second filters to drivers with total_trips >= 4 AND average rating below 3.0. JOIN to drivers and show driver_name, total_trips, and avg_rating, ordered worst rating first.

with driver_stats as (
    select driver_id, count(*) as total_trips, round(avg(rider_rating), 2) as avg_rider_rating 
    from safari.trips 
    group by driver_id 
),
low_rated_drivers as (
    select driver_id, total_trips, avg_rider_rating 
    from driver_stats
    where total_trips >= 4 and avg_rider_rating < 3
)
select 
    d.driver_name,
    lrd.total_trips,
    lrd.avg_rider_rating
from safari.drivers d 
join low_rated_drivers lrd
on d.driver_id = lrd.driver_id 
order by lrd.avg_rider_rating asc;

-- C2. Above-Average Spenders - Subquery, Then CTE
-- Part 1: Solve this using a correlated subquery - "which riders have spent more than the average total spend across all riders who've taken at least one trip?" Part 2: Rewrite your answer using one or more CTEs instead. Show rider_name and total_spent for both versions, and be ready to explain which one you'd rather maintain
-- The Subquery
select r.rider_name, sum(t.fare) as total_spend 
from safari.riders r
join safari.trips t 
on r.rider_id = t.rider_id 
group by r.rider_id
having sum(t.fare) > (select round(avg(fare), 2) from safari.trips);

-- The CTE 

with rider_spend as (
   select rider_id, sum(fare) as total_spend 
   from safari.trips 
   group by rider_id 
)
select
	r.rider_name,
	rs.total_spend 
from safari.riders r 
join rider_spend rs 
on r.rider_id = rs.rider_id 
where rs.total_spend > (select round(avg(total_spend), 2) from rider_spend);

-- C3. Riders Who Pay More Per Trip Than Average
-- Write a CTE that computes each rider's average fare per trip. Separately, work out the overall average fare across all 40 trips. Show riders whose personal average fare is above that overall average, ordered highest first.

with rider_average_fare as (
   select rider_id, round(avg(fare), 2) as avg_fare
   from safari.trips 
   group by rider_id 
)
select 
     r.rider_name,
     raf.avg_fare
from safari.riders r
join rider_average_fare raf
    on r.rider_id = raf.rider_id
where raf.avg_fare > (select round(avg(fare), 2) from safari.trips)
order by raf.avg_fare desc;

-- C4. Top 3 Riders - Window Function Preview
-- Write a CTE that ranks riders by total_spent using RANK() OVER (ORDER BY total_spent DESC), then filter the outer query to rank <= 3. 

with rider_total_spent as (
   select 
       rider_id,
       sum(fare) as total_spent
   from safari.trips 
   group by rider_id 
),
total_spent_rank as (
   select
       rider_id,
       total_spent,
       rank() over(order by total_spent desc) as spent_rank
    from rider_total_spent 
) 
select 
    r.rider_name,
    tsr.total_spent,
    tsr.spent_rank
from riders r 
join total_spent_rank tsr 
on r.rider_id = tsr.rider_id 
where tsr.spent_rank <= 3;

-- C5. Best Rating Among the Busiest Drivers
-- Write two chained CTEs: the first computes each driver's total_trips and avg_rating. The second keeps only drivers whose total_trips is ABOVE the average trips-per-driver. Show all qualifying drivers ordered by avg_rating, highest first.

with driver_stats as (
    select
        driver_id,
        count(*) as total_trips,
        round(avg(rider_rating), 2) as avg_rating
    from safari.trips
    group by driver_id
),
above_avg_drivers as (
    select
        driver_id,
        total_trips,
        avg_rating
    from driver_stats
    where total_trips > (select avg(total_trips) from driver_stats)
)
select
    d.driver_name,
    aad.total_trips,
    aad.avg_rating
from safari.drivers d
join above_avg_drivers aad
    on d.driver_id = aad.driver_id
order by aad.avg_rating desc;

-- C6. Challenge - Design Your Own
-- Pick a business question of your own about SafariRide that needs at least two steps to answer (for example: revenue earned per kilometre driven, or a loyalty score combining trip count and average rating). Write it using chained CTEs
-- My Question - "Which drivers generate the most revenue per kilometre driven, among drivers who've done at least 3 trips — and do the most 'efficient' drivers also tend to be highly rated, or is efficiency decoupled from rider satisfaction?"

with driver_totals as (
    select
        driver_id,
        count(*) as total_trips,
        sum(fare) as total_revenue,
        sum(distance_km) as total_distance,
        round(avg(rider_rating), 2) as avg_rating
    from safari.trips
    group by driver_id
),
driver_efficiency as (
    select
        driver_id,
        total_trips,
        total_revenue,
        total_distance,
        avg_rating,
        round(total_revenue / total_distance, 2) as revenue_per_km
    from driver_totals
    where total_trips >= 3
)
select
    d.driver_name,
    de.total_trips,
    de.revenue_per_km,
    de.avg_rating
from safari.drivers d
join driver_efficiency de
    on d.driver_id = de.driver_id
order by de.revenue_per_km desc;


select * from safari.trips;
select * from safari.riders;
select * from safari.drivers;
    