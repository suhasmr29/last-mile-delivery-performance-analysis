-- Q1: Write a query to find the SLA breach percentage 
-- for each zone, ordered from worst to best.
with sla as(
select z.zone_name,o.promised_delivery_time,o.actual_delivery_time
from orders o inner join zones z on o.zone_id=z.zone_id)

select zone_name,count(*)as total_orders,round(100*avg(actual_delivery_time>promised_delivery_time),2)as percent
from sla group by zone_name order by percent desc;


-- Q2: Which driver has the highestnumber of late deliveries in the last
-- 30 days of data? Write the query.
with drive as( 
select d.driver_id,d.name,o.promised_delivery_time,o.actual_delivery_time,o.order_time
from drivers d inner join orders o 
on d.driver_id=o.driver_id
where o.order_time>=(select max(order_time)from orders)-interval 30 day),

res as(select driver_id,name,count(*)as late,rank()over(order by count(*) desc)as rnk
from drive where actual_delivery_time>promised_delivery_time
group by driver_id,name)

select driver_id,name,late from res where rnk=1;


-- Q3: Using a window function, calculate each driver's on-time delivery rate
-- and rank them within their zone.
with rak as(
select z.zone_name,d.driver_id,d.name,o.actual_delivery_time,o.promised_delivery_time
from orders o inner join drivers d on o.driver_id=d.driver_id
inner join zones z on d.zone_id=z.zone_id),

res as(
select zone_name,driver_id,name,count(*)as total,
round(100*avg(promised_delivery_time>=actual_delivery_time),2)as percentage,
rank()over(partition by zone_name order by 
round(100*avg(promised_delivery_time>=actual_delivery_time),2)desc)as rnk
from rak
group by zone_name,driver_id,name)

select zone_name,driver_id,name,total,percentage,rnk from res order by zone_name,percentage desc;


-- Q4: Write a query to find the rolling 7-day average delivery delay 
-- (in minutes) across all orders.
with daily_delay as(
select date(actual_delivery_time)as delivery_date,
avg(timestampdiff(minute,promised_delivery_time,actual_delivery_time))as avg_delay
from orders where actual_delivery_time is not null
group by delivery_date)

select delivery_date,round(avg_delay,2)as avg_delay,
round(avg(avg_delay)over(order by delivery_date
rows between 6 preceding and current row),2)as rolling
from daily_delay
order by delivery_date;


-- Q5: How would you identify orders where the delay is an outlier
-- compared to that zone's average?
with ord as(
select order_id,zone_id,
timestampdiff(minute,promised_delivery_time,actual_delivery_time)as delay
from orders 
where actual_delivery_time is not null),

res as(
select order_id,zone_id,delay,
percent_rank()over(partition by zone_id order by delay)as pr_rnk
from ord)

select * from res
where pr_rnk<=0.10 or pr_rnk>=0.90
order by zone_id,pr_rnk;


-- Q6: If you saw Zone B's on-time rate dropby 15% month-over-month, what steps would you 
-- take to investigate before presenting to stakeholders?
with monthly as(
select date_format(o.order_time,'%Y-%m')as month,
count(*)as orders,
round(100*avg(o.promised_delivery_time>=o.actual_delivery_time),2)as on_time
from orders o join zones z on o.zone_id=z.zone_id
where z.zone_name='zone B' and o.actual_delivery_time is not null
group by month) 

select month,orders,on_time,
lag(on_time)over(order by month)-on_time as dropp
from monthly;

with month as (
select z.zone_name,count(*)as orders,
date_format(o.order_time,'%Y-%m')as month,
round(100*avg(o.promised_delivery_time>=o.actual_delivery_time),2)as on_time
from orders o join zones z on o.zone_id=z.zone_id
where o.actual_delivery_time is not null
group by z.zone_name,month
)

select zone_name,orders,month,on_time,
lag(on_time)over(partition by zone_name order by month)-on_time as dropp
from month
order by zone_name,month;

select z.zone_name,date_format(o.order_time,'%Y-%m')as month,
count(*),count(distinct o.driver_id)as drivers,
round(count(*)/count(distinct o.driver_id),1)as orders_perdriver,
round(100*avg(promised_delivery_time>=actual_delivery_time),2)as on_time
from orders o join zones z on o.zone_id=z.zone_id
where o.actual_delivery_time is not null
group by z.zone_name,month
order by z.zone_name,month;

select hour(order_time)as hr,
count(*)as orders,
round(100*avg(promised_delivery_time>=actual_delivery_time),2)as on_time
from orders where actual_delivery_time is not null
group by hr order by hr;

select case when dayofweek(order_time)in(1,7)then 'Weekend' else 'weekday' end as in_wknd,
count(*)as orders,round(100*avg(promised_delivery_time>=actual_delivery_time),2)as on_time
from orders where actual_delivery_time is not null
group by in_wknd;

select z.zone_name,case when dayofweek(o.order_time)in(1,7)then 'Weekend' else 'weekday'end as in_wknd,
count(*)as orders,round(100*avg(o.promised_delivery_time>=o.actual_delivery_time),2)as on_time
from orders o join zones z on o.zone_id=z.zone_id
 where actual_delivery_time is not null
group by z.zone_name,in_wknd
order by z.zone_name,in_wknd;


-- Q7: How would you define "SLA breach" as a metric, and why does that definition
-- matter for downstream decisions?
with delays as(
select
order_id,zone_id,
timestampdiff(second,promised_delivery_time,actual_delivery_time)/60 as delay
from orders where actual_delivery_time is not null)

select case
          when delay<=0 then 'on time'
          when delay<=15 then '1-15min'
          when delay<=30 then '16-30 min'
          when delay<=60 then '31-60min'
          when delay<=120 then '61-120min'
          else '120+min'
          end as bucket,
          count(*)as orders,
          round(100*count(*)/sum(count(*))over(),2)as pct
          from delays group by bucket order by bucket;
          
with delays as(
select
order_id,zone_id,
timestampdiff(second,promised_delivery_time,actual_delivery_time)/60 as delay
from orders where actual_delivery_time is not null)

select z.zone_name,
count(*)as orders,round(100*avg(d.delay>0),2)as breach_pct,
round(100*avg(d.delay>120),2)as sever_breach_pct
from delays d join zones z on d.zone_id=z.zone_id
group by z.zone_name order by breach_pct desc;


-- Q8: Between "average delivery delay" and "% of orders breaching SLA," 
-- which metric would you present to leadership and why?
with delays as (select
order_id,zone_id,
timestampdiff(second,promised_delivery_time,actual_delivery_time)/60 as delay
from orders where actual_delivery_time is not null)

select z.zone_name,
round(avg(d.delay>0),1)as avg_delay,
round(100*avg(d.delay>0),2)as breach_pct
from delays d join zones z on d.zone_id=z.zone_id
group by z.zone_name order by breach_pct desc;


-- Q9: If underperforming drivers are concentrated in specific zones, 
-- how would you distinguish a "driver problem" from a "zone problem" 
-- (e.g., traffic, distance, volume)?
with driver_perf as(
select zone_id,driver_id,
count(*)as tot,
round(100*avg(promised_delivery_time>=actual_delivery_time),2)as on_time
from orders where actual_delivery_time is not null
group by zone_id,driver_id),

averg as(
select *,round(avg(on_time)over(partition by zone_id),2)as zone_avg
from driver_perf
)

select *,round(on_time-zone_avg,2)as vs_zone_avg
from averg
order by zone_id,on_time;

with driver_perf as(
select zone_id,driver_id,
count(*)as tot,
round(100*avg(promised_delivery_time>=actual_delivery_time),2)as on_time
from orders where actual_delivery_time is not null
group by zone_id,driver_id)

select d.driver_id,d.name,d.join_date,dp.on_time
from driver_perf dp join drivers d on dp.driver_id=d.driver_id
where dp.zone_id in(1,2)
order by dp.on_time;


select z.zone_name,
round(100*avg(promised_delivery_time>=actual_delivery_time),2)as zone_on_time,
(select round(100*avg(promised_delivery_time>=actual_delivery_time),2)
from orders where actual_delivery_time is not null)as net_on_time
from orders o 
join zones z on o.zone_id=z.zone_id
where o.actual_delivery_time is not null
group by z.zone_name order by zone_on_time;


with driver_perf as(
select zone_id,driver_id,count(*)as tot,
sum(promised_delivery_time>=actual_delivery_time)as on_time_orders,
round(100*avg(promised_delivery_time>=actual_delivery_time),2)as on_time
from orders 
where actual_delivery_time is not null
group by zone_id,driver_id),

flagged as(
select *,on_time-avg(on_time)over(partition by zone_id)as vs_zone_avg
from driver_perf
)

select z.zone_name,
round(100*sum(on_time_orders)/sum(tot),2)as all_drivers,
round(100*sum(case when vs_zone_avg >-10 then on_time_orders end)
/sum(case when vs_zone_avg>-10 then tot end),2)as excl_weak_drivers
from flagged f join zones z on f.zone_id=z.zone_id
group by z.zone_name
order by z.zone_name;


-- Q10: A stakeholder asks "why are deliveries late on weekends?" 
-- how would you structure your investigation using this data?
with d as(
select z.zone_name,round(100*avg(case when dayofweek(o.order_time)not in(1,7)
then o.promised_delivery_time >= actual_delivery_time end),2)as weekday,
round(100*avg(case when dayofweek(o.order_time) in(1,7)
then o.promised_delivery_time >= actual_delivery_time end),2)as weekend
from orders o join zones z  on o.zone_id=z.zone_id
where o.actual_delivery_time is not null
group by z.zone_name)

select *,
round(weekday-weekend,2)as gap 
from d  order by zone_name;

select case when dayofweek(order_time)in(1,7)then 'weekend' else 'weekday' end as day_type,count(*)as orders,
round(avg(timestampdiff(minute,order_time,promised_delivery_time)),1)as avg_promised_min,
round(avg(timestampdiff(minute,order_time,actual_delivery_time)),1)as avg_actual_min
from orders 
where actual_delivery_time is not null
group by day_type;

with d as(
select driver_id,round(100*avg(case when dayofweek(order_time)not in(1,7)
then promised_delivery_time >= actual_delivery_time end),2)as weekday,
round(100*avg(case when dayofweek(order_time) in(1,7)
then promised_delivery_time >= actual_delivery_time end),2)as weekend
from orders where actual_delivery_time is not null
group by driver_id)

select count(*)as drivers,
sum(weekday>weekend)as worse_on_weekends,
round(avg(weekday-weekend),2)as avg_weekend_drop
from d;












          
		












