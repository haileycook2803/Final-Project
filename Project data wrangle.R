library(rinat)

clarkia <- get_inat_obs(query = "Clarkia purpurea", maxresults = 1000)


names(clarkia)
str(clarkia)


library(jsonlite)

obs <- fromJSON(
  "https://api.inaturalist.org/v1/observations/367656623"
)

names(obs$results)
obs$results$annotations

url <- paste0(
  "https://api.inaturalist.org/v1/observations?",
  "taxon_name=Clarkia%20purpurea&",
  "place_id=10&",
  "controlled_attribute_id=12&",
  "controlled_value_id=13&",
  "per_page=200"
)

flowers <- fromJSON(url)
nrow(flowers$results)
names(flowers$results)
head(flowers$results$location)

library(tidyr)
library(dplyr)

flowers_df <- flowers$results %>%
  separate(location,
           into = c("latitude", "longitude"),
           sep = ",",
           convert = TRUE)

names(flowers_df)


library(terra)
library(geodata)

wc <- worldclim_global(
  var = "bio",
  res = 10,
  path = tempdir()
)

env <- extract(
  wc,
  flowers_df[, c("longitude","latitude")]
)

head(env)
clim <- env[, c(
  "wc2.1_10m_bio_1",   # Annual mean temperature
  "wc2.1_10m_bio_4",   # Temperature seasonality
  "wc2.1_10m_bio_12",  # Annual precipitation
  "wc2.1_10m_bio_15"   # Precipitation seasonality
)]

pca <- prcomp(env, scale. = TRUE)

summary(pca)
biplot(pca)
