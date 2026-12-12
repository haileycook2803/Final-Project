# Effect of Climate Niche on Flowering Phenology for Oregon Native Wildflowers

**Question:** Are differences in flowering phenology among Oregon prairie
wildflowers associated with differences in climatic niche?

Final project for MA678 Applied Statistical Modeling, Fall 2026. Author: Hailey Cook

## Summary

Using research-grade iNaturalist observations of six native Oregon wildflowers
matched to WorldClim climate data, I tested whether flowering day of year
(DOY) is associated with climate as well as whether species differ in their climate
responses. Species differ strongly in baseline flowering time (early vs. late
bloomers), but have largely overlapping climatic niches. Climate explains
additional variation in DOY, and species differ in which climate variables
they respond to, with annual temperature being the strongest predictor.

## Data

**Species:** *Camassia quamash*, *Clarkia purpurea*, *Collinsia grandiflora*,
*Gilia capitata*, *Lupinus bicolor*, *Plectritis congesta*

- **iNaturalist:** observations pulled through the iNaturalist API
  (`place_id = 10`, Oregon) on 12/11/2026. Filters: annotated as
  flowering and research grade. Two implausible January records were removed,
  leaving 3,960 observations. Because iNaturalist data change over time,
  re-running the pull later may give different counts. Begin at line 255,
  loading in `wildflower_data.csv`, to reproduce code.
- **WorldClim 2.1:** bioclimatic variables at 10 arc-minute resolution
  (downloaded with the `geodata` package): annual mean temperature (bio1),
  annual precipitation (bio12), and precipitation seasonality (bio15).
  Temperature seasonality (bio4) was extracted but dropped from the models
  because it is strongly correlated with annual precipitation (r = -0.81).

## Files

- `Final Project.Rmd`: full analysis (data wrangling, EDA, models,
  diagnostics). Knit this file to reproduce the results.
- `Final-Project.html`: rendered output of the analysis. 
- `wildflower_data.csv`: the exact dataset used in the analysis
  (research-grade flowering observations with extracted WorldClim values).
- `species_table.html`: summary table of observations per species, used in
  the presentation.
- `report/`: LaTeX write-up. `slides/`: class presentation.

## Reproducing the analysis

Requires R version 4.4.2 (2024-10-31 ucrt). Install the packages the analysis loads:

```r
install.packages(c("tidyverse", "jsonlite", "gt", "ggridges",
                   "corrplot", "lme4", "lmerTest", "emmeans", "car","performance", "mgcv",
                   "maps", "terra", "geodata"))
```

To reproduce the results:

1. Keep `wildflower_data.csv` in the same folder as `Final Project.Rmd`.
2. Knit `Final Project.Rmd`. By default (`use_saved_data <- TRUE` in the
   second code chunk), the analysis loads the saved CSV, so it reproduces the
   reported results exactly and needs no internet connection.

To rebuild the dataset from scratch, set `use_saved_data <- FALSE`. This
re-pulls observations from the iNaturalist API and downloads WorldClim data,
which takes several minutes and requires an internet connection. Because
iNaturalist data change over time, counts and results may differ from those
reported.

## Methods

**Cleaning.** Scientific names were reduced to species (dropping subspecies).
Records with DOY < 40 (two January observations, implausible for these
species) were removed. Nine late-season records (DOY > 250) were retained,
and a sensitivity analysis showed results were unchanged without them.

**Models** (response: flowering DOY; climate predictors standardized):

1. `DOY ~ species`
2. `DOY ~ species + annual_temp + annual_precip + precip_seasonality`
3. `DOY ~ species * (annual_temp + annual_precip + precip_seasonality)`
4. Model 3 plus a random intercept for location (0.1° grid cell) to account
   for spatial clustering of observations

Models 1-3 were compared with nested F-tests and AIC. Species-specific
climate slopes were estimated with `emmeans::emtrends`. Model 4 was fit as a
robustness check for spatial non-independence.

## Main findings

- Species differ in baseline flowering time, but their climatic niches overlap
  heavily, so niche differences do not explain the gap between early and
  late bloomers.
- Adding climate improved model fit substantially, and species-specific
  climate responses improved it further (species × climate interaction).
- Temperature effects are strongest in *Camassia* and *Plectritis* and hold up
  after accounting for spatial clustering. Several smaller effects (for
  example, precipitation seasonality) weaken or disappear.

## Limitations

iNaturalist sampling is non-random (clustered near roads and cities).
WorldClim variables are long-term averages at a coarse resolution, not
year-specific weather. Elevation is not modeled. Residuals are right-skewed.
With six species, inference about species-level niche is limited. Results are
associations, not causal effects.

## Data sources

iNaturalist contributors (https://www.inaturalist.org).  
Fick & Hijmans (2017),
WorldClim 2: new 1-km spatial resolution climate surfaces for global land
areas. *International Journal of Climatology*.
