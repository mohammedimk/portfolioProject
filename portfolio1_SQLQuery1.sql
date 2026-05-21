select * 
from [dbo].[CovidDeaths$] 
where continent is not null
order by 3, 4


select * 
from [dbo].[CovidVaccinations$] order by 3, 4


select location, date, total_cases, new_cases, total_deaths, population 
from [dbo].[CovidDeaths$] order by 1, 2

-- looking at total cases vs total deaths
-- shows likelihood of dying if you contact covid in your country
select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from [dbo].[CovidDeaths$]
where location like '%states%'

--- looking at  the total cases vs population
-- shows what percentage of population got covid

select location, date, population, total_cases,  (total_cases/population)*100 as CasePercentage
from [dbo].[CovidDeaths$]
where location like '%states%' order by 1, 2

-- looking at countries with highest infection rate
select location, population, max(total_cases) as HighestInfectionCount,  max((total_cases/population))*100
as PercentPopulationInfected
from [dbo].[CovidDeaths$]
-- where location like '%states%' 
Group by location, population
order by PercentPopulationInfected desc


--showing countries with highest Death Count per population

select location, max(cast(total_deaths as int)) as TotalDeathCount
from [dbo].[CovidDeaths$]
-- where location like '%states%' 
where continent is not null
Group by location
order by TotalDeathCount desc

-- lets break things down by continent

select continent, max(cast(total_deaths as int)) as TotalDeathCount
from [dbo].[CovidDeaths$]
-- where location like '%states%' 
where continent is not null
Group by continent
order by TotalDeathCount desc

--showing the continents with the highest death count
select continent, max(cast(total_deaths as int)) as TotalDeathCount
from [dbo].[CovidDeaths$]
-- where location like '%states%' 
where continent is not null
Group by continent
order by TotalDeathCount desc

-- global numbers 

select date, sum(new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_deaths, (SUM(cast(new_deaths as int))/SUM(new_cases))*100
as DeathPercentage--, total_deaths,  (total_deaths/total_cases)*100 as DeathPercentage
from [dbo].[CovidDeaths$]
-- where location like '%states%' order by 1, 2
where continent is not null
group by date
order by 1,2 


-- looking at total population vs vaccinations
 
select dea.continent, dea.location, dea.date, population, vac.new_vaccinations, 
SUM(cast(vac.new_vaccinations as int)) over (partition by dea.location, dea.date) as RollingPeopleVaccinations
--,(RollingPeopleVaccinations/population)*100
from [dbo].[CovidDeaths$] dea 
join [dbo].[CovidVaccinations$] vac
	on dea.location=vac.location
	and dea.date = vac.date
where dea.continent is not null
order by 2, 3

--- use CTE

with PopvsVac(continent, location, date, population, new_vaccinations,RollingPeopleVaccinations) as
(
select dea.continent, dea.location, dea.date, population, vac.new_vaccinations, 
SUM(cast(vac.new_vaccinations as int)) over (partition by dea.location, dea.date) as RollingPeopleVaccinations
--,(RollingPeopleVaccinations/population)*100
from [dbo].[CovidDeaths$] dea 
join [dbo].[CovidVaccinations$] vac
	on dea.location=vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2, 3

 )

 select *, (RollingPeopleVaccinations/population)*100
 from PopvsVac


 -- temp table

 Drop Table if exists #PercentagePopulationVaccinated
 create Table #PercentagePopulationVaccinated
 (continent nvarchar(255),
 location nvarchar(255),
 Date datetime,
 population numeric,
 New_vaccinations  numeric,
 RollingPeopleVaccinations numeric
 )

 

 insert into #PercentagePopulationVaccinated

select dea.continent, dea.location, dea.date, population, vac.new_vaccinations, 
SUM(cast(vac.new_vaccinations as int)) over (partition by dea.location, dea.date) as RollingPeopleVaccinations
--,(RollingPeopleVaccinations/population)*100
from [dbo].[CovidDeaths$] dea 
join [dbo].[CovidVaccinations$] vac
	on dea.location=vac.location
	and dea.date = vac.date
--where dea.continent is not null
--order by 2, 3

 select *, (RollingPeopleVaccinations/population)*100
 from #PercentagePopulationVaccinated


--- creating view to store data for later visualizations

create view PercentPopulationVaccinated as 

select dea.continent, dea.location, dea.date, population, vac.new_vaccinations, 
SUM(cast(vac.new_vaccinations as int)) over (partition by dea.location, dea.date) as RollingPeopleVaccinations
--,(RollingPeopleVaccinations/population)*100
from [dbo].[CovidDeaths$] dea 
join [dbo].[CovidVaccinations$] vac
	on dea.location=vac.location
	and dea.date = vac.date
where dea.continent is not null
-- order by 2, 3


select *
from PercentPopulationVaccinated
