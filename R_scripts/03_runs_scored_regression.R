# Title:   Explaining Runs Scored Using Multiple Linear Regression
# File:    03_runs_scored_regression.R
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

# Import data and select runs scored + offensive predictors
df <- import(
  here("data", "05_mlb_team_stats_final_2006_2021.xlsx")
) %>%
  as_tibble() %>%
  select(R, HR, BA, BBper, GBper, FBper) %>%
  print()

# Scatterplot matrix of all variables (can take a moment)
df %>% ggpairs()

# Example scatterplot: Runs vs Ground Ball Percentage with regression line
df %>% 
  ggplot(aes(R, GBper)) +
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

# Summaries of standardized training data & SD of runs scored
summary(train)
sd(train$R)

# Move outcome (R) to the first column
train %<>%           
  select(
    R,  
    everything()   
  ) %>%
  print()

# Fit a multiple linear regression model with R as a function 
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

# Train the linear regression model with caret using R as the target
# and all other variables as predictors, using repeated CV
model <- train(R ~ ., data = train, 
               method = "lm",
               trControl = train_control)

# Print cross-validated performance metrics and model details
print(model)


# -------------------#
### END Train MLMRM ###
# -------------------#


# MULTIPLE REGRESSION (test) ######################################

# Standardize all variables in the testing set
test %<>%        
  scale() %>%  
  as_tibble() %>%
  print()

# Summaries of standardized testing data & SD of runs scored
summary(test)
sd(test$R)

# Prepare testing data: move R to the first column
test %<>%           
  select(
    R,  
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

sessionInfo()


# CLEAN UP #################################################

# rm(list = ls()) 
# p_unload(all) 
# graphics.off() 
# cat("\014") 

#-----------------#
## END OF PROGRAM ##
#-----------------#
