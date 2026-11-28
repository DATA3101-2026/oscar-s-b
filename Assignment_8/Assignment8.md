# Assignment 8: Interpreting and Communicating about Different Data Sources


DATA 3101

## Part 1: Heron sightings within the search area

![Base R heron plot](BaseRHeronPlot.png)

Now with the maps addition we can see the coastline boundaries. Still
shows the location of heron reports but gives greater spatial info

## Part 2: iNaturalist observations in 2026

![Daily observations 2026](DailyObs2026.png)

geom_col seemed like the correct choice because it only draws one bar
per day with the height set to count. geom_line would have connected the
daily counts into a single line, which isn’t what we are wanting to do.

The earliest date was “2026-04-22”, this is because get_inat_obs()
returns the most recent observations first. Since we’re only querying
5000 it must have run out of entries before reaching earlier into the
year.

## Part 3: Why is one date range so busy?

The number of daily uploads is generally less than the number of
observations but the dates match up

The busiest month is by far late september and early october.

Because this increase in observations is so start between the january
and the summer months compared to september, it is likely that this is
related to the start of the fall term

Classes may task students with logging iNaturalist observations before
the colder winter months begin.

1.  Classes organizing students to collect info for assignments
2.  Seasonal, september is one of the best times before it gets too cold
3.  Many more people back in Sackville after Summer break.
4.  iNaturalist bioblitz event was going on
    https://www.inaturalist.org/projects/inat-worldwide-bioblitz-2026

## Part 4: A three-panel heron figure with cowplot

![Three-panel heron figure](HeronCowplot.png)

Decided to use facet_wrap() because it seemed simple and well
documented. Used for temperature and precipitation because of their
different units and on stacked panels was the most visually clear.

Heron sightings picked up when temperatures were high and dropped in the
later months when temperatures dropped. This may be because herons are
partially migratory birds paired with less people outside in the cold
months to spot them.
