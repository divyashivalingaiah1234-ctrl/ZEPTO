------ ZEPTO PROJECT 
DROP TABLE IF EXISTS zepto

CREATE TABLE zepto(
					sku_id serial primary key,
					Category	varchar(120),
					name varchar(120),
					mrp numeric(8,2),
					discountPercent	numeric(5,2),
					availableQuantity int,
					discountedSellingPrice numeric(8,2),
					weightInGms int,
					outOfStock	boolean,
					quantity int

				);

copy
zepto(Category, name, mrp,	discountPercent, availableQuantity,	discountedSellingPrice, weightInGms, outOfStock, quantity)
from 'D:\Projects(github)\zepto_v2.csv'
delimiter','
CSV Header;

select * from zepto;
------ Data exploration 
select count(*) from zepto;

---- to check null value 
select * from zepto
limit 10;

select * from zepto 
where name is null
or 
 mrp is null
or 
 category is null
or
discountPercent is null
or 
availableQuantity is null
or
 discountedSellingPrice is null
or  
 weightInGms is null
or 
 outOfStock is null
or 
 quantity is null

---- different products category 
select distinct category 
from zepto 
order by category;

--- how many products are in stock and outofstock
select outOfStock, count  (sku_id)
from zepto
group by outOfStock;

--- check the products present multiple times
select name, count (sku_id) as "number of SKU's"
from zepto 
group by name
having count(sku_id) > 1
order by count(sku_id) desc;

--- data cleaning

--- check the product might be 0
select * from zepto
where mrp = 0
or
discountedSellingPrice = 0;

delete from zepto 
where mrp=0;

--- converting the price to standard price 

update zepto 
set mrp = mrp/100.0,
discountedSellingPrice = discountedSellingPrice /100.0;

select mrp, discountedSellingPrice from zepto ;

-- Q1. Find the top 10 best-value products based on the discount percentage.
select distinct name,mrp ,discountedSellingPrice 
from zepto 
order by discountedSellingPrice desc
limit 10;


--Q2.What are the Products with High MRP but Out of Stock
select distinct name, mrp 
from zepto where outOfStock = TRUE and mrp>300
order by mrp desc;
--Q3.Calculate Estimated Revenue for each category
select category ,
sum(discountedSellingPrice* availableQuantity) as total_revenue
from zepto 
group by category 
order by total_revenue;


-- Q4. Find all products where MRP is greater than ₹500 and discount is less than 10%.
select distinct mrp , name, discountPercent 
from zepto 
where mrp>500 and discountPercent <10
order by mrp desc, discountPercent desc;

-- Q5. Identify the top 5 categories offering the highest average discount percentage.
select  category,
round(avg(discountPercent),2) as avg_discount
from zepto
group by category 
order by avg_discount desc
limit 5;

select *from zepto
-- Q6. Find the price per gram for products above 100g and sort by best value.
select distinct name, weightingms, discountedSellingPrice,
round (discountedSellingPrice / weightingms,2) as price_per_grams
from zepto 
where weightingms>=100
order by price_per_grams;
--Q7.Group the products into categories like Low, Medium, Bulk.
select distinct name,weightingms,
case when weightingms < 1000 then 'LOW'
when weightingms < 5000 then 'medium'
else 'bluk'
end as weight_category 
from zepto;

--Q8.What is the Total Inventory Weight Per Category 
select category ,
sum(weightingms*availableQuantity) as total_weight
from zepto 
group by category 
order by total_weight;



