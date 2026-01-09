# Title:   Explaining Runs Allowed Using Multiple Linear Regression
# File:    04_runs_allowed_regression.R
# Project: MLB_Team_Success_Analysis_2025

# INSTALL AND LOAD PACKAGES ################################

# Install pacman ("package manager") & load required packages
if (!require("pacman")) install.packages("pacman")
pacman::p_load(GGally, magrittr, pacman, rio, tidyverse, caret, car, here)

# Confirm project root
stopifnot(basename(here()) == "MLB_Team_Success_Analysis_2025")

# Set random seed for reproducible train/test split
set.seed(145)

# LOAD AND PREPARE DATA ####################################

# Import data and select runs allowed + pitching/fielding predictors
df <- import(
  here("data", "05_mlb_team_stats_final_2006_2021.xlsx")
) %>%
  as_tibble() %>%
  select(RA, SV, HRA, BA_BA, SOPR, BBPR, PO, DP) %>% 
  print()

# Scatterplot matrix of all variables (can take a moment)
df %>% ggpairs()

# Example scatterplot: Runs Allowed vs Saves with regression line
df %>% 
  ggplot(aes(RA, SV)) +
  geom_point(size = 3) +
  geom_smooth(method = lm)

# Random 70/30 train–test split
train <- df %>% sample_frac(.7)
test  <- df %>% anti_join(train)

# MULTIPLE REGRESSION (train) ######################################

# Standardize all variables in the training set
train %<>%        
  scale() %>%  
  as_tibble() %>%
  print()

# Summaries of standardized training data & SD of runs allowed
summary(train)
sd(train$RA)

# Move outcome (RA) to the first column
train %<>%           
  select(
    RA,  
    everything()   
  ) %>%
  print()

# Fit a multiple linear regression model with RA as a function 
# of all other standardized predictors
train %>% lm() 

# Save model fitted on training data
explaining_runs_1 <- train %>% lm()

# Show model object
explaining_runs_1

# Summarize regression model (coefficients, R^2, etc.)
explaining_runs_1 %>% summary()

# Calculate variance inflation factors (VIF) to assess multicollinearity
vif_values <- vif(explaining_runs_1)
vif_values

# Compute confidence intervals for regression coefficients
explaining_runs_1 %>% confint()

# Define cross-validation settings: 10-fold CV repeated 3 times
train_control <- trainControl(method = "repeatedcv",
                              number = 10, repeats = 3)

# Train the linear regression model with caret using RA as the target
# and all other variables as predictors, using repeated CV
model <- train(RA ~ ., data = train, 
               method = "lm",
               trControl = train_control)

# Print cross-validated performance metrics and model details
print(model)

sessionInfo()


# -------------------#
### END Train MLMRM ###
# -------------------#


# MULTIPLE REGRESSION (test) ######################################

# Standardize all variables in the testing set
test %<>%        
  scale() %>%  
  as_tibble() %>%
  print()

# Summaries of standardized testing data & SD of runs allowed
summary(test)
sd(test$RA)

# Prepare testing data: move RA to the first column
test %<>%           
  select(
    RA,  
    everything()   
  ) %>%
  print()

# Fit a multiple linear regression model on the standardized test data
test %>% lm() 

# Save model fitted on the test data
explaining_runs_2 <- test %>% lm()

# Show model object for test data
explaining_runs_2

# Summarize regression model for test data
explaining_runs_2 %>% summary()

# Compute confidence intervals for coefficients (test model)
explaining_runs_2 %>% confint()



# CLEAN UP #################################################

# rm(list = ls()) 
# p_unload(all) 
# graphics.off() 
# cat("\014") 

#-----------------#
## END OF PROGRAM ##
#-----------------#
