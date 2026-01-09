# Title:    Predicting MLB Playoff Appearances Using a Decision Tree
# File:     02_playoff_decision_tree.R
# Project:  MLB_Team_Success_Analysis_2025

# INSTALL AND LOAD PACKAGES ################################

# Install pacman ("package manager") if needed, then load required packages
if (!require("pacman")) install.packages("pacman")
pacman::p_load(GGally, caret, magrittr, pacman, rio, rattle, tidyverse, here)

# LOAD AND PREPARE DATA ####################################

# Import team-level data and select playoff outcome + key predictors
df <- import(
  here("data", "05_mlb_team_stats_final_2006_2021.xlsx")
) %>%
  as_tibble() %>%
  select(Playoffs, DefEff, WHIP, OPS, PO, HR) %>%
  print()

# PARTITION DATA ###########################################

# Set random seed for reproducible train/test split
set.seed(38)

# Random 70/30 split into training and testing sets
train <- df %>% sample_frac(.7)
test <- df %>% anti_join(train)

# EXPLORE TRAINING DATA ####################################

# Bar chart of playoff vs non-playoff teams in the training set
train %>%
  ggplot() + 
  geom_bar(aes(x = Playoffs, fill = Playoffs)) + 
  theme(legend.position = "none")

# MODEL TRAINING DATA ######################################

# Train a decision tree classifier on training data with k-fold cross-validation
dt <- train(
  Playoffs ~ .,      # Predict Playoffs using all other variables
  data = train,      # Use training data
  method = "rpart",  # Recursive partitioning (decision tree)
  trControl = trainControl(method = "cv")  # k-fold cross-validation (default 10-fold)
)

# Show overall training process summary and resampling results
dt

# Show details of the final fitted decision tree model
dt$finalModel

# Plot final decision tree structure for interpretation
dt$finalModel %>%
  fancyRpartPlot(
    main = "Predicting Playoffs",
    sub = "Training Data"
  )

# Predict playoff outcome on training set
Playoffs_p <- dt %>%  # predicted classes
  predict(newdata = train)

# Compute confusion matrix and accuracy on training data
table(
  actualclass = train$Playoffs, 
  predictedclass = Playoffs_p
) %>%
  confusionMatrix() %>%
  print()

# VALIDATE ON TEST DATA ####################################

# Predict playoff outcome on test set
Playoffs_p <- dt %>%
  predict(newdata = test)

# Compute confusion matrix and accuracy on test data
table(
  actualclass = test$Playoffs, 
  predictedclass = Playoffs_p
) %>%
  confusionMatrix() %>%
  print()

sessionInfo()


# CLEAN UP #################################################

# rm(list = ls())
# p_unload(all)
# graphics.off()
# cat("\014")  

#------------------#
## END PROGRAM ####
#------------------#
