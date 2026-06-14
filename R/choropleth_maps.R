rm(list=ls())
library(tidyr)
library(stringr)
library(dplyr)
library(choroplethr)
library(blscrapeR)
library(car)
library(stargazer)

x <- read.csv("data/Counties.csv") #this csv contains various data about each county
y <- read.csv("data/wage.csv")
y[,"area_fips"] <- str_replace(y[,"area_fips"],"^0","")
wage <- y[which(y$own_code == "5"),c('area_fips',"avg_annual_pay")]
names(wage)[1]<- "FIPS"
wage <- wage[-1,]
wage <- wage[-which(wage[2]==0),]

diverse <- x[,c("FIPS","White","Black","Hispanic","Asian","Amerindian","Other")]
# #normalizing vector
diverse[,2:7] <- diverse[,2:7]/100
diverse <- cbind(FIPS = diverse[,1],diverse[,2:7])
diverse <- na.omit(diverse)

for (i in 1:nrow(diverse)) {
  diverse[i,2:7] <- diverse[i,2:7]/sum(diverse[i,2:7])
}

#creating a function to find E_score
E_county <- function(index,races) {
  values <- c()
  for (i in 1:length(races)) {
    if (races[index,i] == 0) {
      values <- 0
      break
    }
    else {
      values <- cbind(values,races[index,i]*log(1/races[index,i]))
    }
  }
  return(sum(values))
}

E_all <- c()
#
for (i in 1:nrow(diverse)) {
  # if (i == 1712 | i == 2674) {
  #   E_all <- cbind(E_all,E_county(i,diverse[,c(2,4,6)]))
  # }
  # else {
  E_all <- cbind(E_all,E_county(i,diverse[,2:7]))
}

E_all = as.vector(E_all)

# E_all <- E_all/max(E_all)
E_all <- E_all*100 #diversity index


diverse <- cbind(diverse,E_all)

data(df_pop_county)

df_pop_county = as_tibble(df_pop_county)
fipsORDER = df_pop_county %>% mutate(population = value) %>% select(-value)

diverse %>%
mutate(value = as.numeric(E_all), region = as.numeric(FIPS)) %>%
select(region,value) %>% right_join(fipsORDER) %>%  select(region, value) %>%
county_choropleth

wage %>%
  mutate(value = as.numeric(avg_annual_pay), region = as.numeric(FIPS)) %>%
  select(region,value) %>% right_join(fipsORDER) %>%  select(region, value) %>%
  county_choropleth
