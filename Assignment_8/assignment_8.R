library(tidyverse)
library(httr2)
library(rinat)
library(RJSONIO)
library(sf) # What is this package?
library(cowplot) # combines several ggplots into one labeled plot
library(maps)




bounds <- c(45.55, -64.7, 46, -64.25)  # south lat, west lon, north lat, east lon
lon_lims <- bounds[c(2, 4)]
lat_lims <- bounds[c(1,3)]
# Search area around Sackville: c(south lat, west lon, north lat, east lon)
heron <- get_inat_obs(query = "Great Blue Heron", bounds = bounds)
obs <- get_inat_obs(bounds = bounds, maxresults = 5000) # Different results:  returns all entries logged within these bounds

png("BaseRHeronPlot.png")
write(toJSON(heron), 'heron_obs_sackville.json')
write(toJSON(obs), 'all_obs_sackville.json')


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


# ---- Part 2: iNaturalist observations in 2026 ----

obs$observed_on <- as.Date(obs$observed_on) # convert observation dates from text to Date format


daily <- obs |>
  count(observed_on) # num observations per day

daily_2026 <- subset(daily, year(daily$observed_on) == 2026)


min(daily_2026$observed_on) # earliest date
max(daily_2026$observed_on) # latest date


ggplot(daily_2026, aes(x = observed_on, y = n)) +
  geom_col(fill = 'darkblue') +
  scale_x_date(limits = c(as.Date('2026-01-01'), max(daily_2026$observed_on)),
               date_breaks = '1 month',
               date_labels = '%b',
               oob = scales::oob_keep) + 
  labs(title = 'Daily iNaturalist Observations around Sackville NB 2026',
       x = 'Date (2026)',
       y = '# observations',
       caption = 'Source: iNaturalist via rinat')

ggsave('DailyObs2026.png', width = 8, height = 5)


# ---- Part 3: Why is one date range so busy? ----
obs$created_at <- as.Date(obs$created_at, tz = 'America/Halifax')
daily_uploads <- obs |> count(created_at)


head(arrange(daily_uploads, desc(n)), 10)


head(arrange(daily, desc(n)))  
head(arrange(daily_uploads, desc(n)))

# The number of daily uploads is generally less than the number of observations but the dates match up
# The busiest month is by far late september and early october.
# Because this increase in observations is so start between the january and the summer months compared to september, it is likely that this is related to the start of the fall term
# Classes may task students with logging iNaturalist observations before the colder winter months begin. 
# 1. Classes organizing students to collect info for assignments
# 2, Seasonal, september is one of the best times before it gets too cold
# 3. Many more people back in Sackville after Summer break.
# 4. iNaturalist bioblitz event was going on https://www.inaturalist.org/projects/inat-worldwide-bioblitz-2026


# ---- Part 4: A three=panel heron figure with cowplot ----
heron$observed_on <- as.Date(heron$observed_on)
heron_2026 <- subset(heron, year(heron$observed_on) == 2026)


date_lims <- c(as.Date('2026-01-01'), max(daily_2026$observed_on))


# Panel A 

map_plot <- ggplot(heron_2026, aes(x = longitude, y = latitude)) + 
  borders('world', fill = 'lightgrey', colour = 'darkgrey') + 
  geom_point(pch = 20) + 
  coord_quickmap(xlim = lon_lims, ylim = lat_lims) + 
  labs(title = 'Heron Sightings 2026', x = 'Longitude (degrees)', y = 'Latitude (degrees)')

# Panel B

heron_daily <- heron_2026 |>
  count(observed_on)

dates_plot <- ggplot(heron_daily, aes(x = observed_on, y = n)) + 
  geom_col(fill = 'darkblue') + 
  scale_x_date(limits = date_lims, date_breaks = '1 month', date_labels = '%b', oob = scales::oob_keep) +
  labs(title = 'Heron Sightings per Day', x = 'Date (2026)', y = '# sightings')


# Panel C: Historical weather at the centre of the search area
weather_hist <- request('https://archive-api.open-meteo.com/v1/archive') |>
  req_url_query(latitude = mean(lat_lims), longitude = mean(lon_lims),
                start_date = format(date_lims[1]), end_date = format(date_lims[2]),
                daily = 'temperature_2m_mean,precipitation_sum',
                timezone = 'America/Halifax') |>
  req_perform() |>
  resp_body_json()

write(toJSON(weather_hist), 'weather_hist_sackville_2026.json') # save weather

weather <- data.frame(
  date = as.Date(unlist(weather_hist$daily$time)),
  temp_C = unlist(weather_hist$daily$temperature_2m_mean),
  precip_mm = unlist(weather_hist$daily$precipitation_sum))


weather_plot <- weather |>
  pivot_longer(c(temp_C, precip_mm)) |>
  ggplot(aes(x = date, y = value)) +
  geom_line() +
  facet_wrap(~name, ncol = 1, scales = 'free_y') +  # separate the y axis for each unit. 
  scale_x_date(limits = date_lims, date_breaks = '1 month', date_labels = '%b') + 
  labs(title = 'Daily Weather', x = 'Date (2026)', y = NULL)

# combine all the plots
heron_figure <- plot_grid(map_plot, dates_plot, weather_plot,
                          labels = "AUTO", ncol = 1, align = 'v', axis = 'lr')
ggsave('HeronCowplot.png', heron_figure, width = 8, height = 12)