rm(list=ls())
library(tidyr)
library(stringr)
library(dplyr)
library(choroplethr)
library(blscrapeR)
library(car)
y <- read.csv("data/wage.csv") #this csv contains median wage data
x <- read.csv("data/Counties.csv") #this csv contains various data about each county
unemployed <- read.csv("data/unemployed.csv")[,c("FIPStxt","Unemployment_rate_2015")]
rural <- read.csv("data/rural_urban.csv")[,c("FIPS","RUCC_2013")]
pop <- read.csv("data/population.csv")[,c("GEO.id2","HD01_VD01")]
names(pop) <- c("FIPS","population")
pop$population <- pop$population/1000
names(unemployed)[1] <- "FIPS"
rural[which(rural$RUCC_2013<=3),2] <- 1
rural[which(rural$RUCC_2013>3),2] <- 0
names(rural)[2] <- "urban"

y[,"area_fips"] <- str_replace(y[,"area_fips"],"^0","")

wage <- y[which(y$own_code == "5"),c('area_fips',"avg_annual_pay")]
names(wage)[1]<- "FIPS"
wage <- wage[-1,]
diverse <- x[,c("FIPS","White","Black","Hispanic","Asian","Amerindian","Other")]
wage <- wage[-which(wage[2]==0),]

confounders <- x[,c(2,4:7,21,38)]
confounders <- merge(confounders,unemployed,by = "FIPS")
confounders <- merge(confounders,rural,by = "FIPS")
confounders <- merge(confounders,pop,by = "FIPS")
names(confounders)[2:5] <- c("<HS",">=HS",">=College","Grad")
confounders <- na.omit(confounders)
diverse <- na.omit(diverse)

diverse[,2:7] <- diverse[,2:7]/100 #turning percent into decimals
confounders <- confounders[,c(1,4,6:10)]

# #normalizing vector
diverse <- cbind(FIPS = diverse[,1],diverse[,2:7] + 0.05 )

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


rm(unemployed)
rm(rural)
rm(x)
rm(y)

diverse <- cbind(diverse,E_all)

data_for_reg <- merge(confounders,diverse[,c("FIPS","E_all")],by = "FIPS")
data_for_reg <- merge(data_for_reg,wage,by = "FIPS")
data_for_reg <- data_for_reg[,c(1:2,4:9)]
data_for_reg <- data_for_reg[complete.cases(data_for_reg),]
names(data_for_reg)[c(3:5,7:8)] <- c("median_age","UE_rate","urban","E_score","Mean_wage")

rm(wage)
rm(diverse)
rm(pop)
#
# # data(df_pop_county)
# #
# # df_pop_county = as_tibble(df_pop_county)
# # fipsORDER = df_pop_county %>% mutate(population = value) %>% select(-value)
# #
# # data_for_reg %>%
# # mutate(value = as.numeric(E_score), region = as.numeric(FIPS)) %>%
# # select(region,value) %>% right_join(fipsORDER) %>%  select(region, value) %>%
# # county_choropleth
# #
# 
# data_for_reg$Mean_wage <- (data_for_reg$Mean_wage/100)
data_for_reg$Mean_wage <- log(data_for_reg$Mean_wage/100)

names(data_for_reg)[8] <- "log_mean_wage"
# names(data_for_reg)[8] <- "mean_wage"

# data_for_reg <- cbind(data_for_reg,E_score_2 = (data_for_reg$E_score)^2)
# data_for_reg <- cbind(data_for_reg, E_score_college = data_for_reg$E_score*data_for_reg$`>=College`)
data_for_reg <- cbind(data_for_reg, E_score_urban = data_for_reg$E_score*data_for_reg$urban)
data_for_reg <- cbind(data_for_reg, ln_population = log(data_for_reg$population))
# data_for_reg <- cbind(data_for_reg, ln_age = log(data_for_reg$median_age))
data_for_reg_urban <- data_for_reg[which(data_for_reg$urban == 1),]
data_for_reg_rural <- data_for_reg[which(data_for_reg$urban == 0),]

wage_reg_urban <- lm(log_mean_wage ~.-FIPS - urban - E_score_urban-population,data = data_for_reg_urban)
wage_reg_rural <- lm(log_mean_wage ~.-FIPS - urban - E_score_urban-population,data = data_for_reg_rural)
# wage_reg <- lm(mean_wage ~. - FIPS,data = data_for_reg)


# sum <- summary(wage_reg)
sum_u <- summary(wage_reg_urban)
sum_r <- summary(wage_reg_rural)

# layout(matrix(1:4,byrow = TRUE,nrow = 2,ncol = 2))

plot(wage_reg_urban)
plot(wage_reg_rural)
