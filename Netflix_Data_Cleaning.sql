use AnalystLab_DA_Intern;
select * from netflix_titles;

select count (*) as Total_Rows
from netflix_titles;
-- the data has 8,807 rows of data and 12 columns

--DATA CLEANING
select country from netflix_titles
where country is null;

select show_id
from netflix_titles where show_id is null;
-- no blank row in show_id, meaning my primary key is correct
-- Business meaning, every one who came to watch the netflix have an id

select type
from netflix_titles where type is null;
-- no blank row in type column

select title from netflix_titles
where title is null;
-- there is no blank data

select director from netflix_titles
where director is null;
-- there are 2,634 rows of blank data

select cast from netflix_titles
where cast is null;
-- there are 825 rows of blank data

select country from netflix_titles
where country is null;
-- there are 830 rows of blank data

select date_added from netflix_titles
where date_added is null;
-- there are 98 rows of blank data

select release_year from netflix_titles
where release_year is null;
-- no blank

select rating from netflix_titles
where rating is null;
-- there are 4 blank rows of data

select duration from netflix_titles
where duration is null;
-- there are 3 blank rows of data

select listed_in from netflix_titles
where listed_in is null;
-- no blank rows of data

select description from netflix_titles
where description is null;
--no blank of rows

-- Handling missing Data
select country from netflix_titles
where country = 'Unknown' ;

update netflix_titles set director = ISNULL(director, 'Unknown') ; 
update netflix_titles set cast = ISNULL(cast, 'Unknown') ; 
update netflix_titles set country = ISNULL(country, 'Unknown') ; 
update netflix_titles set rating = ISNULL(rating, 'Not_Rated') ; 
update netflix_titles set duration = ISNULL(duration, 'Unknown') ; 


-- checking and removing lead and trailing spaces
select * from netflix_titles where title <> LTRIM(RTRIM(title)) ;
-- no lead or trailing spaces

-- checking for invalid values
select distinct type
from netflix_titles;
-- well written already

select * from netflix_titles where rating like '%min% ';

select title, rating, duration from netflix_titles
where rating like '%min% ';
-- found out that some duration are misplaced in rating column
-- solution
update netflix_titles set duration = rating,
rating ='UR' where rating like '%min%' and duration = 'Unknown' ;
-- UR mean Unrated

select distinct type, duration from netflix_titles
where duration like '%Seasons%' ;

select * from netflix_titles
where (type = 'Movies'  and duration like 'Seasons' )
or (type = 'TV Show' and duration like '%Seasons' );
-- its normal because, above 1 season should have 's'


-- checking date format
select date_added from netflix_titles
where try_convert(date, date_added) is null
and date_added is not null ;

-- checking date type
exec sp_help netflix_titles;


-- DATE ADDED REMOVAL
select *, case when date_added is null then 'Unknown' else 'Available'
end as date_added_status from  netflix_titles;
-- date added contains missing values.
-- the rows were retained because the missing data does not affect the identity of the title
-- null values were flagged as 'unknown'  for reporting purposes to avoid unnecessary data loss

-- ADDING THE DATE_ADDED_STATUS COLUMN
alter table netflix_titles
add date_added_status varchar (20) ;

update netflix_titles set date_added_status = case when date_added is null then 'Unknown' else 'Available'
end ;
-- to check
select date_added_status, count (*) as Total from netflix_titles group by date_added_status ;

-- CHECKING FOR DUPLICATE

select show_id, count (*) as duplicate_count
from netflix_titles group by show_id having count(*) > 1;
-- no duplicates

select title, count (*) as duplicate_count
from netflix_titles group by title having count(*) > 1;
-- there are 8 rows which repeated twice

select title, type, release_year, count (*) as duplicate_count
from netflix_titles group by type, release_year, title
having count(*) > 1;

select *
from netflix_titles
WHERE title IN (
    'Esperando La Carroza',
    'Love In A Puff',
    '22-Jul',
    '15-Aug',
    '9-Feb',
    'Sin senos sí hay paraíso' )
order by title;
-- Assumptions documented

-- Duplicate removal
with cte as ( select *, Row_Number() over ( partition by title, type,director,cast,country, date_added,release_year,
rating,duration,listed_in, description
order by show_id ) as rn from netflix_titles )
delete from cte where rn > 1;

-- Splits multi-country strings into individual rows, so each title-country pair counts once
select trim(value) AS country_split, COUNT(*) AS title_count
FROM netflix_titles
cross apply string_split(country, ',')
where country is not null
group by TRIM(value)
order by title_count DESC;

-- Actual distinct country count (the number that should replace 749)
select count(distinct trim(value)) AS Actual_Total_Countries
FROM netflix_titles
cross apply string_split(country, ',')
where country is not null;

select * from netflix_titles;
