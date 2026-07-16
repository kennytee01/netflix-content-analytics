-- EDA PROCESS
-- Business Question
-- 1. How many title are on netflix?
select count (*) as Total_Titles from netflix_titles;

-- 2. how many movies vs TV Shows?
select type, count (*) as Total_Content from netflix_titles
group by type 
order by Total_Content desc;

--3. which country contribute the most content?
select top 10 country,count (*) as Top_countries from netflix_titles
group by country
order by Top_countries desc;

--4. which year release year have the most titles?
 

--5. which ratings are most common?
select rating, count(*) as most_rated from netflix_titles
group by rating
order by most_rated desc ;

--6. which genres are the most common?
select top 10 listed_in, count(*) as most_genres from netflix_titles
where director is not null
group by listed_in
order by most_genres desc ;

--7. which directors have produced the most netflix titles?
select top 10 director, count(*) as best_director from netflix_titles where director is not null
group by director
order by best_director desc ;

--8. how has netflix's content addition changed over time?
select year(date_added) as year_added, count (*) as content_addition from netflix_titles
where date_added is not null
group by year(date_added)
order by year_added ;

-- 9. what is the distribution of movies and tv shows across rating?
select type, rating, count (*) as Total_Content from netflix_titles
group by type, rating
order by type, Total_Content;

-- 10. which countries produces the most movies over time?
select top 10 country,year(date_added) as year_added, count(*) as most_movies from netflix_titles
where type = 'Movie' and country is not null
group by country, year(date_added)
order by most_movies asc;