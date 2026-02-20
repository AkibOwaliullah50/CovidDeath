SELECT * FROM coviddeath.coviddeath where continent is not null order by 3,4;
#SELECT * FROM coviddeath.covidvactination order by 3,4;
select location, date ,total_cases, new_cases,total_deaths, population
FROM coviddeath.coviddeath where continent is not null order by location,date;

# total_cases vs total_deaths
# Shows likelihood of dying if you affected in covid
select location, date ,total_cases,total_deaths, (total_deaths/total_cases)*100 as deathpercentage
FROM coviddeath.coviddeath  where location like '%states%' and continent is not null order by location,date;

# Total cases vs population
# Shows what percentages of population got covid
select location, date , population,total_cases, (total_cases/population)*100 as infected_percentage
FROM coviddeath.coviddeath  where location like '%states%' and continent is not null order by location,date;

# Countries with highest infected rate compared to population
select location, population, max(total_cases) as HighestInfectionCount, max((total_cases/population))*100 as Max_infected_percentage
FROM coviddeath.coviddeath where continent is not null group by location,population order by Max_infected_percentage desc;

#Countries with highest death count per population
select location,max(total_deaths) as Total_Death_Count from coviddeath.coviddeath 
where continent is not null group by location
order by Total_Death_Count desc;

# Continents with highest death count per population
Select location, max(total_deaths) as Total_Death_Count from coviddeath.coviddeath 
where continent is null group by location order by Total_Death_Count desc;

# Global numbers
select date, sum(new_cases) as Total_cases, sum(new_deaths) as Total_deaths, 
sum(new_deaths)/sum(new_cases)*100  as Death_percentage
from coviddeath.coviddeath where continent is not null group by date order by 1,2;

# Total
select sum(new_cases) as Total_cases, sum(new_deaths) as Total_deaths, 
sum(new_deaths)/sum(new_cases)*100  as Death_percentage
from coviddeath.coviddeath where continent is not null order by 1,2;

# covidvactination
select * from coviddeath.covidvactination;
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations 
from coviddeath.coviddeath as dea join coviddeath.covidvactination as vac 
on dea.location=vac.location and dea.date=vac.date where dea.continent is not null
order by 1,2,3;

# Total population vs vactination
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(vac.new_vaccinations) over (partition by dea.location order by dea.location, dea.date) 
Rolling_People_Vacctination from coviddeath.coviddeath as dea join coviddeath.covidvactination as vac 
on dea.location=vac.location and dea.date=vac.date where dea.continent is not null
order by 1,2,3;

# With CTE
with PopvsVac
as(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(vac.new_vaccinations) over (partition by dea.location order by dea.location, dea.date) as
Rolling_People_Vacctination from coviddeath.coviddeath as dea join coviddeath.covidvactination as vac 
on dea.location=vac.location and dea.date=vac.date where dea.continent is not null
) 
select *,(Rolling_People_Vacctination/population)*100  from PopvsVac;

# temp table

drop table if exists PercentPopulationVaccinated;
CREATE TABLE PercentPopulationVaccinated (
    Continent VARCHAR(255),
    Location VARCHAR(255),
    Date DATETIME,
    Population NUMERIC,
    New_vaccinations NUMERIC,
    RollingPeopleVaccinated NUMERIC
);

INSERT INTO PercentPopulationVaccinated
SELECT 
    dea.continent, 
    dea.location, 
    dea.date, 
    dea.population, 
    vac.new_vaccinations,
    SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.date) as RollingPeopleVaccinated 
FROM coviddeath.coviddeath dea 
JOIN coviddeath.covidvactination vac 
    ON dea.location = vac.location 
    AND dea.date = vac.date 
WHERE dea.continent IS NOT NULL;

SELECT *, (RollingPeopleVaccinated / Population) * 100 AS PercentPopulationVaccinated
FROM PercentPopulationVaccinated;

#create view
create view PercentPopulationVaccinated1 as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(vac.new_vaccinations) over (partition by dea.location order by dea.location, dea.date) as
Rolling_People_Vacctination from coviddeath.coviddeath as dea join coviddeath.covidvactination as vac 
on dea.location=vac.location and dea.date=vac.date where dea.continent is not null;

#create view 
create view Total_death_Continent as
Select location, max(total_deaths) as Total_Death_Count from coviddeath.coviddeath 
where continent is null group by location order by Total_Death_Count desc;

SELECT * FROM coviddeath.total_death_continent;