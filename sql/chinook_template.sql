/* =====================================================================
   CHINOOK MUSIC STORE — STUDENT ANSWER TEMPLATE
   ===================================================================== */

USE chinook;


/* =====================================================================
   OBJECTIVE QUESTIONS
   ===================================================================== */

-- O1.
-- Does any table have missing values or duplicates? If yes how would you
-- handle it ?

-- SQL answer (O1a):
-- Duplicate primary-key check on customer
SELECT customer_id, COUNT(*) AS cnt
FROM customer
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- SQL answer (O1b):
-- NULL profile: customer table
SELECT
    SUM(company IS NULL) AS null_company,
    SUM(state IS NULL) AS null_state,
    SUM(postal_code IS NULL) AS null_postal_code,
    SUM(phone IS NULL) AS null_phone,
    SUM(fax IS NULL) AS null_fax
FROM customer;

-- SQL answer (O1c):
-- NULL profile: track table
SELECT
    SUM(composer IS NULL) AS null_composer,
    SUM(album_id IS NULL) AS null_album_id,
    SUM(genre_id IS NULL) AS null_genre_id
FROM track;
/*
1. There are 3 tables containing actual SQL NULL values: customer, employee, track
   No tables have duplicate primary-key records, but 2 tables contain business-level duplicate values: playlist and track.
2. Missing Values (NULLs):
   - `customer`: `company`, `state`, `postal_code`, `fax` have NULL values.
   - `employee`: `reports_to` has 1 NULL (Andrew Adams, General Manager).
   - `track`: `composer` and `bytes` contain NULLs.
   - `invoice`: Some `billing_state` fields are stored as NULL or the literal string 'None'.
3. Handling Strategy:
   - For categorical analysis (like state/company), use COALESCE(state, 'N/A') or IFNULL.
   - Never drop rows with NULL company/fax as they represent B2C individuals.
   - Self-referencing FK (`reports_to` IS NULL) correctly indicates the organizational hierarchy root.
*/

-- O2.
-- Find the top-selling tracks and top artist in the USA and identify their
-- most famous genres.

-- Top-selling tracks in the USA, ranked by revenue and then units.
SELECT 
    t.name AS track_name,
    art.name AS artist_name,
    g.name AS genre_name,
    SUM(il.quantity * il.unit_price) AS revenue,
    SUM(il.quantity) AS units_sold
FROM invoice i
JOIN invoice_line il ON i.invoice_id = il.invoice_id
JOIN track t ON il.track_id = t.track_id
JOIN album al ON t.album_id = al.album_id
JOIN artist art ON al.artist_id = art.artist_id
JOIN genre g ON t.genre_id = g.genre_id
WHERE i.billing_country = 'USA'
GROUP BY t.name, art.name, g.name
ORDER BY units_sold DESC, revenue DESC
LIMIT 5
;

-- Top artist in the USA and that artist's best-selling genres.
SELECT 
    art.name AS artist_name,
    SUM(il.quantity * il.unit_price) AS revenue,
    SUM(il.quantity) AS units_sold
FROM invoice i
JOIN invoice_line il ON i.invoice_id = il.invoice_id
JOIN track t ON il.track_id = t.track_id
JOIN album al ON t.album_id = al.album_id
JOIN artist art ON al.artist_id = art.artist_id
JOIN genre g ON t.genre_id = g.genre_id
WHERE i.billing_country = 'USA'
GROUP BY art.artist_id, art.name, g.name
ORDER BY units_sold DESC
LIMIT 5
;

-- O3.
-- What is the customer demographic breakdown (age, gender, location) of
-- Chinook's customer base?

-- Age and gender cannot be calculated: customer has no birth_date/age or
-- gender column. The available location breakdown is:
-- 1
SELECT 
    country,
    COALESCE(state, 'N/A') AS state,
    city,
    COUNT(distinct customer_id) AS customer_count
FROM customer
GROUP BY country, state, city
ORDER BY customer_count   DESC, country ASC;

-- 2
SELECT 
    country,
    COUNT(distinct customer_id) AS customer_count
FROM customer
GROUP BY country
ORDER BY country ASC;

-- O4.
-- Calculate the total revenue and number of invoices for each country, state,
-- and city:

select 
	billing_country as country,
	billing_state as state,
    billing_city as city,
    count(invoice_id) as num_invoices,
    sum(total) as total_revenue
from invoice
group by 
	billing_country,
	billing_state,
    billing_city
order by 
	billing_country asc, 
    total_revenue desc
;


-- O5.
-- Find the top 5 customers by total revenue in each country

with ranked_customers as (
	select
		c.country,
        concat(c.first_name,' ',c.last_name) as customer_name,
        sum(i.total) as total_revenue, 
        dense_rank() over(
			partition by c.country
            order by sum(i.total) desc
            ) as rnk
	from customer c
    join invoice i 
		on c.customer_id = i.customer_id
	group by 
		c.country,
        customer_name
)
select * from ranked_customers
where rnk <= 5
;

-- O6.
-- Identify the top-selling track for each customer

with trackSales as (
	select
		c.customer_id,
        t.name as track_name,
		sum(il.quantity) as units,
		row_number() over(
			partition by c.customer_id 
            order by sum(il.quantity) desc , t.track_id asc
			) as ranking
	from customer c
    join invoice i
		on c.customer_id = i.customer_id
    join invoice_line il
		on i.invoice_id = il.invoice_id 
    join track t 
		on t.track_id = il.track_id
	group by 
		c.customer_id,
        t.name,
		t.track_id
)
select 
	customer_id,
    track_name,
    units
from trackSales
where ranking = 1
order by customer_id asc
;


-- O7.
-- Are there any patterns or trends in customer purchasing behavior (e.g.,
-- frequency of purchases, preferred payment methods, average order value)?

-- Payment method is not available: invoice contains no payment_method field.
-- Frequency and order-value analysis can still be performed:

-- Store Wide Averages
with invoiceTracks as (
select 
	invoice_id, 
    SUM(quantity) AS tracks_per_invoice
from invoice_line
group by invoice_id
), 
customer_invoice_counts AS (
select
	c.customer_id,
    count(i.invoice_id) as invoice_count
from customer c
left join invoice i 
	on i.customer_id = c.customer_id
group by
	c.customer_id
)
select
ROUND(
	(select avg(total) from invoice), 2) as avg_order_value,
ROUND(
	(select avg(invoice_count) from customer_invoice_counts), 2) as avg_invoices_per_customer,
ROUND(
	(select avg(tracks_per_invoice) from invoiceTracks), 2) as avg_tracks_per_invoice
;

-- Per-customer behavior profile
select
	c.customer_id,
	concat(c.first_name, ' ', c.last_name) as customer_name,
	count(i.invoice_id) as num_orders,
	round(avg(i.total), 2) as avg_order_value,
	round(sum(i.total), 2) as total_spend,
	datediff(max(i.invoice_date), min(i.invoice_date)) as tenure_days
from customer c
join invoice i 
	on i.customer_id = c.customer_id
group by 
	c.customer_id, 
    c.first_name, 
    c.last_name
order by 
	total_spend desc, 
    c.customer_id
;


-- O8.
-- What is the customer churn rate?

with last_activity as (
	select 
		c.customer_id,
        max(i.invoice_date) as last_purchase_date
	from customer c
    join invoice i
		on i.customer_id = c.customer_id
	group by c.customer_id
),
churn as (
	select
		case
			when last_purchase_date is null 
            or last_purchase_date < date_sub((select max(invoice_date) from invoice), interval 3 month) 
			then 1 else 0
		end as churned
    from last_activity
)
select 
	count(*) as total_cutomers,
    sum(churned) as churned_customers,
    round(100 * sum(churned) / count(*), 2) as churn_rate_pct
from churn
;

-- O9.
-- Calculate the percentage of total sales contributed by each genre in the
-- USA and identify the best-selling genres and artists.

-- Genre share of sales in the USA:
with usa_genre as (
	select
		g.name as genre,
		round(sum(il.quantity * il.unit_price), 2) as genre_revenue
	from invoice i 
	join invoice_line il
	on il.invoice_id = i.invoice_id
	join track t 
	on t.track_id = il.track_id
	join genre g
	on g.genre_id = t.genre_id
	where i.billing_country = 'USA'
	group by genre
)
select
	genre,
    genre_revenue,
    round(100 * genre_revenue / sum(genre_revenue) over(),2) as pct_of_usa_sales
from usa_genre
order by 
	genre_revenue desc, 
    genre asc
;

-- O10.
-- Find customers who have purchased tracks from at least 3 different genres

select 
	c.customer_id,
    concat(first_name, ' ', last_name) as customer_name,
    count(distinct t.genre_id) as distinct_genres
from customer c
join invoice i
on c.customer_id = i.customer_id
join invoice_line il
on il.invoice_id = i.invoice_id
join track t
on t.track_id = il.track_id
group by 
	c.customer_id, 
    customer_name
having distinct_genres >= 3
order by 
	distinct_genres desc, 
    c.customer_id asc
;

-- O11.
-- Rank genres based on their sales performance in the USA

with usa_genre_sales as (
	select
		g.name as genre,
		round(sum(il.quantity * il.unit_price), 2) as revenue,
        dense_rank() over(order by sum(il.quantity * il.unit_price) desc
		) as sales_rank
	from invoice i 
	join invoice_line il
	on il.invoice_id = i.invoice_id
	join track t 
	on t.track_id = il.track_id
	join genre g
	on g.genre_id = t.genre_id
	where i.billing_country = 'USA'
	group by genre
)
select
    genre,
    revenue,
    sales_rank
from usa_genre_sales
order by revenue desc
;

-- O12.
-- Identify customers who have not made a purchase in the last 3 months

with lastPurcahse as (
	select
		c.customer_id,
		concat(c.first_name, ' ', c.last_name) as customer_name,
		c.country,
		max(date(i.invoice_date)) as last_purchase_date
	from customer c
	left join invoice i
	on c.customer_id = i.customer_id
	group by 
		c.customer_id,
		customer_name,
		c.country
)
select *
from lastPurcahse
where last_purchase_date is null
	or last_purchase_date < date_sub((select max(invoice_date) from invoice), interval 3 month)
order by 
	last_purchase_date desc
;


/* =====================================================================
   SUBJECTIVE QUESTIONS
   ===================================================================== */

-- S1.
-- Recommend the three albums from the new record label that should be
-- prioritised for advertising and promotion in the USA based on genre
-- sales analysis.

select
	al.album_id,
    al.title as album_name,
    group_concat(
		distinct g.name 
        order by g.name
        separator ','
        ) as genre_name,
    sum(il.unit_price * il.quantity) as revenue
from invoice i
join invoice_line il
on i.invoice_id = il.invoice_id
join track t
on t.track_id = il.track_id
join album al
on al.album_id = t.album_id
join genre g
on g.genre_id = t.genre_id
where i.billing_country = 'USA'
group by 
	al.album_id,
    album_name
order by revenue desc
limit 3
;

-- S2.
-- Determine the top-selling genres in countries other than the USA and
-- identify any commonalities or differences.

 with country_rnk as (
 select
	i.billing_country as country,
    g.name as genre_name,
    sum(il.quantity) as total_tracks_sold,
    sum(il.unit_price * il.quantity) as total_revenue,
    dense_rank() over(
        partition by i.billing_country
        order by sum(il.quantity) desc
    ) as rnk
from invoice i 
    join invoice_line il
    on il.invoice_id = i.invoice_id
    join track t 
    on t.track_id = il.track_id
    join genre g
    on g.genre_id = t.genre_id
where i.billing_country <> 'USA'
group by 
	i.billing_country, 
    g.name
)
select
	country,
    genre_name as top_selling_genre,
    total_tracks_sold,
    total_revenue
from country_rnk
where rnk <= 3
order by country
;
-- To identify commonalities and differences I have found top three selling genres for each country.  

-- S3.
-- Customer Purchasing Behavior Analysis: How do the purchasing habits
-- (frequency, basket size, spending amount) of long-term customers differ
-- from those of new customers? What insights can these patterns provide
-- about customer loyalty and retention strategies?

with InvoiceBasketSize as (
select 
	i.invoice_id,
    sum(il.quantity) as tracks_per_invoice
from invoice i
join invoice_line il
on i.invoice_id = il.invoice_id
group by invoice_id
),
CustomerTenureProfile AS (
select 
	c.customer_id,
    concat(c.first_name, ' ', c.last_name) as customer_name,
    min(i.invoice_date) as first_order,
    max(i.invoice_date) as last_order,
    count(distinct i.invoice_id) as total_orders,
    sum(i.total) as total_money_spent,
    round(avg(i.total), 2) as average_order_value,
    round(avg(bskt.tracks_per_invoice), 2) as avg_basket_size,
    datediff(max(i.invoice_date) , min(i.invoice_date)) as tenure_days
from customer c
join invoice i
on i.customer_id = c.customer_id
join InvoiceBasketSize bskt
on bskt.invoice_id = i.invoice_id 
group by 
	c.customer_id,
    customer_name
)
select
	case
		when tenure_days > 730 then 'Long-Term (>2 yrs)'
        when tenure_days between 365 and 730 then 'Mid-Term (1-2 yrs)'
        else 'Short-Term (<1 yr)'
	end as customer_purchase_behavior,
    count(*) as total_customer_count,
    round(avg(total_orders), 2) as avg_orders_placed,
    round(avg(avg_basket_size), 2) as avg_basket_size,
    round(avg(average_order_value), 2) as avg_order_value,
    round(avg(total_money_spent), 2) as avg_lifetime_spent
from CustomerTenureProfile
group by customer_purchase_behavior
;
	

-- S4.
-- Product Affinity Analysis: Which music genres, artists, or albums are
-- frequently purchased together by customers? How can this information
-- guide product recommendations and cross-selling initiatives?

-- genres purchased together
select 
	g1.name as genre_1,
    g2.name as genre_2,
    count(distinct il1.invoice_id) as times_bought_together
from invoice_line il1
    join invoice_line il2
    on il1.invoice_id = il2.invoice_id
    and il1.track_id < il2.track_id
    join track t1 
    on t1.track_id = il1.track_id
    join track t2 
    on t2.track_id = il2.track_id
    join genre g1
    on g1.genre_id = t1.genre_id
    join genre g2
    on g2.genre_id = t2.genre_id
where g1.genre_id < g2.genre_id
group by g1.genre_id, g1.name, g2.genre_id, g2.name
order by times_bought_together desc
;

-- Albums purchased together
select 
	al1.title as album_1,
    al2.title as album_2,
    count(distinct il1.invoice_id) as times_bought_together
from invoice_line il1
    join invoice_line il2
    on il1.invoice_id = il2.invoice_id
    and il1.track_id < il2.track_id
    join track t1 
    on t1.track_id = il1.track_id
    join album al1
    on al1.album_id = t1.album_id
    join track t2 
    on t2.track_id = il2.track_id
    join album al2
    on al2.album_id = t2.album_id
where al1.album_id < al2.album_id
group by 
	al1.album_id, 
    al1.title, 
    al2.album_id, 
    al2.title
order by times_bought_together desc
;


-- S5.
-- Regional Market Analysis: Do customer purchasing behaviors and churn rates
-- vary across different geographic regions or store locations? How might
-- these correlate with local demographic or economic factors?

with dateanchor as (
	select
		max(invoice_date) as max_date
	from invoice i
),
customer_sales as (
	select
		c.customer_id,
        c.country,
        count(i.invoice_id) as total_orders,
        coalesce(sum(i.total), 0) as total_money_spent,
        max(date(i.invoice_date)) as last_order_date
	from customer c
    left join invoice i
    on i.customer_id = c.customer_id
    group by 
		c.customer_id,
        c.country
),
regionalSales as (
	select
		country,
        count(*) as customer_base,
        sum(total_orders) as total_orders,
        round(sum(total_money_spent) / nullif(sum(total_orders), 0), 2) as avg_order_value,
        sum(total_money_spent) as total_money_spent,
        sum(
			case
				when last_order_date is null
				or datediff((select max_date from dateanchor) , last_order_date) > 180
				then 1
				else 0
			end) as churnCnt
	from customer_sales
    group by
        country
)
select
	country,
    customer_base,
    total_orders, 
    avg_order_value,
    total_money_spent,
    churnCnt,
    round((100 * churnCnt / customer_base), 2) as churnPct
from regionalSales
order by country desc
;


-- S6.
-- Customer Risk Profiling: Based on customer profiles (age, gender, location,
-- purchase history), which customer segments are more likely to churn or
-- pose a higher risk of reduced spending? What factors contribute to this
-- risk?

with customerRisk as (
	select 
		c.customer_id,
        concat(c.first_name, ' ', c.last_name) AS customer_name,
        c.country,
        max(date(i.invoice_date)) as last_purchase_date,
        count(i.invoice_id) as total_orders,
        coalesce(sum(i.total), 0) as total_money_spent,
        datediff((select max(invoice_date) from invoice), max(i.invoice_date)) as days_since_last_order
	from customer c
    left join invoice i
    on i.customer_id = c.customer_id
    group by 
		c.customer_id,
        customer_name,
        c.country
)
select
	customer_id,
    customer_name,
    country,
    total_orders,
    total_money_spent,
    last_purchase_date,
    case
		when days_since_last_order > 180 and total_money_spent < avg(total_money_spent) then 'High Risk'
        when days_since_last_order between 90 and 180 then 'Medium Risk'
        else 'Low Risk'
    end as risk_profile 
from customerRisk 
group by 
	customer_id,
    customer_name,
    country,
    total_orders,
    total_money_spent
order by 
    total_money_spent desc,
	total_orders asc
;


-- S7.
-- Customer Lifetime Value Modeling: How can you leverage customer data
-- (tenure, purchase history, engagement) to predict the lifetime value of
-- different customer segments? This could inform targeted marketing and
-- loyalty program strategies. Can you observe any common characteristics
-- or purchase patterns among customers who have stopped purchasing?

with customerActitvity as(
	select 
		c.customer_id,
        concat(c.first_name, ' ', c.last_name) AS customer_name,
        c.country,
        count(i.invoice_id) as total_orders,
        coalesce(sum(i.total), 0) as total_money_spent,
        round(avg(i.total), 2) as avg_order_value,
        max(date(i.invoice_date)) as last_purchase_date,
        datediff((select max(invoice_date) from invoice) , max(i.invoice_date)) as days_since_last_order,
        round(
			datediff(max(i.invoice_date) , min(i.invoice_date))
            / nullif((count(i.invoice_id) - 1), 0)
		, 2) as avg_gap_in_purchases
	from customer c
    left join invoice i
    on i.customer_id = c.customer_id
    group by 
		c.customer_id,
        customer_name,
        c.country
)
select
	customer_id,
    customer_name,
    country,
    last_purchase_date,
    total_orders,
    total_money_spent,
    avg_order_value,
    avg_gap_in_purchases,
    case
		when days_since_last_order > 180 then 'Stopped Purchasing' else 'Active' 
    end as customer_segment,
    round(
		total_money_spent + 
        case
			when days_since_last_order <= 180 and avg_gap_in_purchases > 0
            then (365.0 / avg_gap_in_purchases) * avg_order_value
            else 0
		end, 2) as projected_1yr_clv
from customerActitvity
order by total_money_spent desc
;


-- S8.
-- If data on promotional campaigns (discounts, events, email marketing) is
-- available, how could you measure their impact on customer acquisition,
-- retention, and overall sales?

/*
Analytical Framework:
1. Lift & Incremental Revenue:
   Compare conversion rates and average basket size between a Campaign Test Group and a 
   Holdout Control Group:
   Lift (%) = ((Revenue_Campaign - Revenue_Control) / Revenue_Control) * 100
2. Customer Acquisition Cost (CAC) vs. CLV:
   Calculate CAC = Campaign Budget / New Customers Acquired.
   Validate whether CLV : CAC >= 3:1.
3. Retention Impact:
   Measure 30/60/90-day repeat purchase retention curves for customers acquired via promotions 
   versus organic cohorts.
*/

-- S9.
-- How would you approach this problem, if the objective and subjective
-- questions weren't given?

-- 1. Understand the business goal and define measurable KPIs.
-- 2. Inspect tables, columns, data types, NULLs, duplicates, and row counts.
-- 3. Build an entity-relationship map and verify joins with key checks.
-- 4. Profile customers, products, geography, sales, recency, frequency, and
--    monetary value before writing conclusions.
-- 5. Form hypotheses, write reproducible SQL, and validate totals against
--    source invoices and invoice lines.
-- 6. Segment results, compare cohorts, and distinguish correlation from cause.
-- 7. Document assumptions and missing fields, then recommend data collection
--    or experiments that would answer unresolved questions.
-- 8. Present results with queries, definitions, limitations, and actions.

-- S10.
-- How can you alter the "Albums" table to add a new column named
-- "ReleaseYear" of type INTEGER to store the release year of each album?

alter table Album 
add column ReleaseYear int
;
/* After adding the column we can populate it with using:-
update Album set ReleaseYear = 2004 where album_id = 16 ;
*/
-- S11.
-- Chinook is interested in understanding the purchasing behavior of customers
-- based on their geographical location. They want to know the average
-- total amount spent by customers from each country, along with the number
-- of customers and the average number of tracks purchased per customer.
-- Write an SQL query to provide this information.

select
    c.country,
    round(sum(il.unit_price * il.quantity) / count(distinct c.customer_id), 2) as avg_amount_spent,
    count(distinct c.customer_id) as total_customers,
    round(sum(il.quantity) / count(distinct c.customer_id), 1) as avg_tracks_purchased
from customer c
join invoice i
on i.customer_id = c.customer_id
join invoice_line il
on il.invoice_id = i.invoice_id
group by 
	c.country
order by
    avg_amount_spent desc, 
    total_customers desc
;
/* ===================================== END OF FILE ===================================== */
