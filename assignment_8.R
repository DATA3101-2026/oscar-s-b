library(tidyverse)
library(httr2)
library(rinat)
library(RJSONIO)
library(sf) # What is this package?
library(cowplot) # NEW: add a description here about what cowplot does
library(maps)




bounds <- c(45.55, -64.7, 46, -64.25)  # south lat, west lon, north lat, east lon
lon_lims <- bounds[c(2, 4)]
lat_lims <- bounds[c(1,3)]
# Search area around Sackville: c(south lat, west lon, north lat, east lon)
heron <- get_inat_obs(query = "Great Blue Heron", bounds = bounds)
obs <- get_inat_obs(bounds = bounds, maxresults = 5000) # Different results:  returns all entries logged within these bounds

png("BaseRHeronPlot.png")



plot(heron$longitude, heron$latitude,
     xlab = 'Longitude (degrees)',
     ylab = 'Latitude (degrees)',
     main = 'Map of Heron Sightings in Sackville NB', # title
     sub = 'Source: iNaturalist via rinat',
     pch = 20,
     col = 'black', # colour of datapoints
     xlim = lon_lims,
     ylim = lat_lims,
     axes = FALSE,
     cex.sub = .7,
     xaxs = 'i',
     yaxs = 'i'
)
    
map("world", add = TRUE, fill = TRUE, col = adjustcolor("lightblue", alpha.f = 0.2), border = "darkgrey")
points(heron$longitude, heron$latitude, pch = 20, col = 'black')
axis(1, at = lon_lims)
axis(2, at = lat_lims)
box()


dev.off()
# Now with the maps addition we can see the coastline boundaries. Still shows the location of heron reports but gives greater spatial info
