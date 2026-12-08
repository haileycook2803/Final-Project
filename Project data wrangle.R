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

url_flowering <- paste0(
  "https://api.inaturalist.org/v1/observations?",
  "taxon_name=Clarkia%20purpurea&",
  "place_id=10&",
  "term_id=12&",
  "term_value_id=13&",
  "per_page=200"
)

flowering <- fromJSON(url_flowering)

#clarkia --------------------------------------

per_page <- 200

first <- fromJSON(
  paste0(url_flowering, "&page=1")
)

n_pages <- ceiling(first$total_results / per_page)

all_results <- list(first$results)

for(i in 2:n_pages) {
  
  tmp <- fromJSON(
    paste0(url_flowering, "&page=", i)
  )
  
  all_results[[i]] <- tmp$results
}

clarkia <- bind_rows(all_results)

nrow(clarkia)

#------------------------------------------------

library(tidyr)
library(dplyr)
library(purrr)

flowering_dat <- clarkia %>%
  mutate(
    species = taxon$preferred_common_name,
    scientific_name = taxon$name
  ) %>%
  select(
    id,
    scientific_name,
    observed_on,
    location,
    annotations
  ) %>%
  separate(
    location,
    into = c("latitude", "longitude"),
    sep = ",",
    convert = TRUE
  ) %>%
  unnest(annotations) %>%
  select(
    id,
    scientific_name,
    observed_on,
    latitude,
    longitude,
    controlled_attribute_id,
    controlled_value_id
  )

annotations <- flowering_dat %>%
  mutate(
    attribute_label = case_when(
      controlled_attribute_id == 12 ~ "Plant Phenology",
      TRUE ~ "Other"
    ),
    value_label = case_when(
      controlled_value_id == 13 ~ "Flowering",
      controlled_value_id == 14 ~ "Fruiting",
      controlled_value_id == 15 ~ "No evidence of flowering",
      TRUE ~ as.character(controlled_value_id)
    )
  )

flowering_only <- annotations %>%
  filter(controlled_value_id == 13) %>%
  select(
    id,
    scientific_name,
    observed_on,
    latitude,
    longitude,
    attribute_label,
    value_label
  )

flowering_only$DOY <- as.numeric(
  format(as.Date(flowering_only$observed_on), "%j")
)

summary(flowering_only$DOY)
hist(flowering_only$DOY)

library(terra)
library(geodata)

wc <- worldclim_global(
  var = "bio",
  res = 10,
  path = tempdir()
)

env <- extract(
  wc,
  flowering_only[, c("longitude","latitude")]
)

climate_reduced <- env[, c(
  "wc2.1_10m_bio_1",   # Annual mean temperature
  "wc2.1_10m_bio_4",   # Temperature seasonality
  "wc2.1_10m_bio_12",  # Annual precipitation
  "wc2.1_10m_bio_15"   # Precipitation seasonality
)]

flowering_climate <- cbind(
  flowering_only,
  climate_reduced
)
flowering_climate <- flowering_climate %>%
  rename(
    annual_temp = wc2.1_10m_bio_1,
    temp_seasonality = wc2.1_10m_bio_4,
    annual_precip = wc2.1_10m_bio_12,
    precip_seasonality = wc2.1_10m_bio_15
  )
head(flowering_climate)

cor(
  flowering_climate[, c(
    "annual_temp",
    "temp_seasonality",
    "annual_precip",
    "precip_seasonality"
  )]
)

pca_data <- flowering_climate[, c(
  "annual_temp",
  "temp_seasonality",
  "annual_precip",
  "precip_seasonality"
)]

#run PCA

pca <- prcomp(
  pca_data,
  center = TRUE,
  scale. = TRUE
)

summary(pca)

round(pca$rotation, 3) #loadings

plot(flowering_climate$annual_precip, flowering_climate$temp_seasonality)

plot(pca$x[,1], pca$x[,2],
     pch = 16,
     col = rgb(0,0,1,0.3),
     xlab = "PC1",
     ylab = "PC2")

flowering_climate$PC1 <- pca$x[,1]
flowering_climate$PC2 <- pca$x[,2]

biplot(
  pca,
  cex = 0.6
)

library(factoextra)

fviz_pca_var(
  pca,
  col.var = "contrib",
  gradient.cols = c("blue","yellow","red"),
  repel = TRUE
)

plot(pca, type = "l")

plot(pca$x[,1])
