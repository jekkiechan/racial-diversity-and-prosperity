rm(list=ls())
library(tidyverse)
library(choroplethr)  # might need to install!
# install.packages("blscrapeR")
library(blscrapeR)
library(lubridate)
x = get_bls_county()
str(x)

# source("http://pages.stat.wisc.edu/~karlrohe/lr333/mapIt2.R")
# pipe it! 
x %>%  select(fips, unemployed_rate)

data(df_pop_county)
df_pop_county = as_tibble(df_pop_county)
fipsORDER = df_pop_county %>% mutate(population = value) %>% select(-value)
# clfips = df_pop_county[,1]
# clfips = as_data_frame(clfips) %>% transmute(region = value)


# x should have two columns, "value" (to be plotted) and "region" (i.e. fips code)
x %>% 
  mutate(value = as.numeric(unemployed_rate), region = as.numeric(fips)) %>% 
  select(region, value) %>% right_join(fipsORDER) %>%  select(region, value) %>% 
  county_choropleth


# next, I want to plot the *growth rate in the labor force* by county,
#   between August 2016 and  2017

# I edited the function get_bls_county to return all states and all months:
source("http://pages.stat.wisc.edu/~karlrohe/lr333/getALLblsCounty.R")
z = get_ALL_bls_county()

z %>% mutate(period  = as.character(period)) %>% 
  filter(period %in% c("2016-08-01","2017-08-01")) %>% 
  select(fips, period,  labor_force) %>% 
  mutate(period = as.character(year(period))) %>% 
  spread(key = period,value = labor_force) %>% 
  transmute(region = as.numeric(fips), value = log(`2017`/`2016`)*100) %>% 
  right_join(fipsORDER) %>%  
  select(region, value) %>% 
  county_choropleth


# if we want to  plot the rate for *employed*?
#   need to change 2 things...
z %>% mutate(period  = as.character(period)) %>% 
  filter(period %in% c("2016-08-01","2017-08-01")) %>% 
  select(fips, period,  employed) %>% 
  mutate(period = as.character(year(period))) %>% 
  spread(key = period,value = employed) %>% #sort by fips code and combine period and labor force
  transmute(region = as.numeric(fips), value = log(`2017`/`2016`)*100) %>% 
  right_join(fipsORDER) %>%  
  select(region, value) %>% 
  county_choropleth



# if we want to  plot the rate for *unemployed*?
#   need to change 2 things...
z %>% mutate(period  = as.character(period)) %>% 
  filter(period %in% c("2016-08-01","2017-08-01")) %>% 
  select(fips, period,  unemployed) %>% 
  mutate(period = as.character(year(period))) %>% 
  spread(key = period,value = unemployed) %>% 
  transmute(region = as.numeric(fips), value = log(`2017`/`2016`)*100) %>% 
  right_join(fipsORDER) %>%  
  select(region, value) %>% 
  county_choropleth  #HUH

z %>% mutate(period  = as.character(period)) %>% 
  filter(period %in% c("2016-08-01","2017-08-01")) %>% 
  select(fips, period,  unemployed) %>% 
  mutate(period = as.character(year(period))) %>% 
  spread(key = period,value = unemployed) %>% 
  transmute(region = as.numeric(fips), value = log(`2017`/`2016`)*100) %>% 
  right_join(fipsORDER) %>%  
  select(region, value) %>% 
  county_choropleth  #HUH???

dat  = z %>% mutate(period  = as.character(period)) %>% 
  filter(period %in% c("2016-08-01","2017-08-01")) %>% 
  select(fips, period,  unemployed) %>% 
  mutate(period = as.character(year(period))) %>% 
  spread(key = period,value = unemployed) %>% 
  transmute(region = as.numeric(fips), value = log(`2017`/`2016`)*100)