drop table if exists zepto;

create table zepto (
sku_id SERIAL PRIMARY KEY,
category VARCHAR(120),
name VARCHAR(100) NOT NULL,
mrp NUMERIC(8,2),
discount_percent NUMERIC(5,2),
available_quantity INTEGER,
discounted_selling_price NUMERIC(8,2),
weight_in_gms INTEGER,
out_of_stock BOOLEAN,	
quantity INTEGER
);

												-- Data Exploration

--count of rows
select count(*)
from zepto;

--sample data
select *
from zepto
limit 10;

--null values
select *
from zepto
where name is null
or
category is null
or
mrp is null
or
discount_percent is null
or
discounted_selling_price is null
or
weight_in_gms is null
or
available_quantity is null
or
out_of_stock is null
or
quantity is null;

--different product categories
select distinct category
from zepto
order by category;

--products in stock vs out of stock
select out_of_stock, count(sku_id)
from zepto
group by out_of_stock;

--product names present multiple times
select name, count(sku_id) as "Number_of_SKUs"
from zepto
group by name
having count(sku_id)>1
order by count(sku_id) desc;

													--Data Cleaning

--products with price = 0
select * from zepto
where mrp= 0 or discounted_selling_price = 0;

delete from zepto
where mrp= 0;

--convert paise to rupees
update zepto
set mrp= mrp/100.0,
discounted_selling_price= discounted_selling_price/100.0;

select mrp, discounted_selling_price
from zepto;

													-- Data Analysis
-- Q1. Find the top 10 best-value products based on the discount percentage.

select distinct name, mrp, discount_percent
from zepto
order by discount_percent desc
limit 10;

-- Q2. What are the Products with High MRP but Out of Stock

select distinct name, mrp
from zepto
where out_of_stock = true and mrp > 300
order by mrp desc;

-- Q3. Calculate Estimated Revenue for each category

select category, sum(discounted_selling_price * available_quantity) as total_rev
from zepto
group by 1
order by 2;

-- Q4. Find all products where MRP is greater than ₹500 and discount is less than 10%.

select name, mrp, discount_percent
from zepto
where mrp>500 and discount_percent <10
order by 1 desc, 2 desc;

-- Q5. Identify the top 5 categories offering the highest average discount percentage.

select category, round(avg(discount_percent), 2) as avg_discount_percent
from zepto
group by 1
order by 2 desc
limit 5;

-- Q6. Find the price per gram for products above 100g and sort by best value.

select distinct name, weight_in_gms, discounted_selling_price, round(discounted_selling_price/weight_in_gms, 2) as price_per_gram
from zepto
where weight_in_gms>100
order by 3 desc;

-- Q7. Group the products into categories like Low, Medium, Bulk.

select name distinct, weight_in_gms,
case when weight_in_gms<1000 then 'low'
	when weight_in_gms<5000 then 'medium'
	else 'bulk'
	end as weight_category
from zepto
order by 2 desc;

-- Q8. What is the Total Inventory Weight Per Category 

select category, sum(weight_in_gms * available_quantity) as Inv_wt_per_cat
from zepto
group by 1
order by 2;
