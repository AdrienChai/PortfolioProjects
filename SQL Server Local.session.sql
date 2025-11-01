Select * 
From CovidDeaths
Where continent is not null
order by 3,4

-- Select * 
-- From CovidVaccinations
-- order by 3,4

Select location, date, total_cases, new_cases, total_deaths, population
From CovidDeaths
order by 1,2

-- Looking at Total Cases vs Total Deaths

Select location, date, total_cases, total_deaths, (CAST(total_deaths AS FLOAT) / total_cases) * 100 AS DeathPercentage
From CovidDeaths
Where location like '%states%'
order by 1,2

-- Looking at Total Cases vs Population

Select location, date, total_cases, Population, (CAST(total_cases AS FLOAT) / population) * 100 AS PercentPopulationInfected
From CovidDeaths
Where location like '%states%'
order by 1,2

-- Looking at Countries with Highest Infection Rate compared to Population

Select location, Population, MAX(total_cases) as HighestInfectionCount, MAX(CAST(total_cases AS FLOAT) / population) * 100 AS PercentPopulationInfected
From CovidDeaths
-- Where location like '%states%'
group by location, population
order by PercentPopulationInfected desc;

-- Showing Continents with Highest Death Count per Population

Select continent, MAX(total_deaths) as TotalDeathCount
From CovidDeaths
-- Where location like '%states%'
Where continent is not null
group by continent
order by TotalDeathCount desc;

-- GLOBAL NUMBERS

Select date, SUM(new_cases) as total_cases, SUM(new_deaths) as total_deaths, SUM(CAST(new_deaths AS FLOAT)) / SUM(new_cases)*100 AS DeathPercentage
From CovidDeaths
-- Where location like '%states%'
where continent is not null
group by date
order by 1,2



-- Looking at Total Population vs Vaccinations

Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(cast(vac.new_vaccinations as int)) OVER (Partition by dea.location Order by dea.date) as RollingPeopleVaccinated
From CovidDeaths dea
JOIN CovidVaccinations vac
    On dea.location = vac.location
    and dea.date = vac.date
where dea.continent is not null
order by 2,3

-- USE CTE

With PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
AS
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(cast(vac.new_vaccinations as float)) OVER (Partition by dea.location Order by dea.date) as RollingPeopleVaccinated
From CovidDeaths dea
JOIN CovidVaccinations vac
    On dea.location = vac.location
    and dea.date = vac.date
where dea.continent is not null
)
Select*, (RollingPeopleVaccinated/Population)*100
From PopvsVac

-- TEMP TABLE

DROP Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(cast(vac.new_vaccinations as int)) OVER (Partition by dea.location Order by dea.date) as RollingPeopleVaccinated
From CovidDeaths dea
JOIN CovidVaccinations vac
    On dea.location = vac.location
    and dea.date = vac.date
where dea.continent is not null

Select*, (RollingPeopleVaccinated/Population)*100
From #PercentPopulationVaccinated

-- Creating View to store data for later visualizations

Create View PercentPopulationVaccinated AS
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(cast(vac.new_vaccinations as int)) OVER (Partition by dea.location Order by dea.date) as RollingPeopleVaccinated
From CovidDeaths dea
JOIN CovidVaccinations vac
    On dea.location = vac.location
    and dea.date = vac.date
where dea.continent is not null

select *
from PercentPopulationVaccinated