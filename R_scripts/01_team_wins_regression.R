# Title:    Predicting Team Wins Using Multiple Linear Regression
# File:     01_team_wins_regression.R
# Project:  MLB_Team_Success_Analysis_2025

# INSTALL AND LOAD PACKAGES ################################

if (!require("pacman")) install.packages("pacman")
pacman::p_load(GGally, magrittr, pacman, rio, tidyverse, caret, car, here)

# Confirm project root
stopifnot(basename(here()) == "MLB_Team_Success_Analysis_2025")

# Set random seed for reproducible train/test splits
set.seed(145)

# LOAD AND PREPARE DATA ####################################

df <- import(
  here("data", "05_mlb_team_stats_final_2006_2021.xlsx")
) %>%
  as_tibble() %>%
  select(W, DefEff, WHIP, OPS, PO, HR) %>%
  print()

# Scatterplot matrix of all variables (can take a moment)
df %>% ggpairs()

# Example scatterplot: Wins vs Defensive Efficiency with regression line
df %>%
  ggplot(aes(W, DefEff)) +
  geom_point(size = 3) +
  geom_smooth(method = lm)

# Random 70/30 train–test split
train <- df %>% sample_frac(.7)
test  <- df %>% anti_join(train, by = names(df))

# -------------------------------
# SCALE USING TRAIN PARAMETERS
# -------------------------------

# Fit scaling parameters on training data only
train_scaled_mat <- scale(train)

train_center <- attr(train_scaled_mat, "scaled:center")
train_scale  <- attr(train_scaled_mat, "scaled:scale")

train_scaled <- as_tibble(train_scaled_mat)

# Apply the SAME scaling to the test data
test_scaled <- as_tibble(
  scale(test, center = train_center, scale = train_scale)
)

# MULTIPLE REGRESSION (train) ######################################

# Summaries of standardized training data & SD of W
summary(train_scaled)
sd(train_scaled$W)

# Ensure outcome (W) is the first column (optional, but keeps your style consistent)
train_scaled <- train_scaled %>%
  select(W, everything()) %>%
  print()

test_scaled <- test_scaled %>%
  select(W, everything()) %>%
  print()

# Fit multiple linear regression on TRAIN only
explaining_wins_model_1 <- lm(W ~ ., data = train_scaled)

# Show model object
explaining_wins_model_1

# Summarize regression model (coefficients, R^2, etc.)
summary(explaining_wins_model_1)

# Calculate variance inflation factors (VIF) for multicollinearity
vif_values <- vif(explaining_wins_model_1)
vif_values

# Compute confidence intervals for regression coefficients
confint(explaining_wins_model_1)

# Cross-validation settings: 10-fold CV repeated 3 times
train_control <- trainControl(
  method = "repeatedcv",
  number = 10,
  repeats = 3
)

# caret cross-validated linear regression (TRAIN only)
cv_model <- caret::train(
  W ~ .,
  data = train_scaled,
  method = "lm",
  trControl = train_control
)

print(cv_model)

# -------------------#
### END Train MLMRM ###
# -------------------#

# TEST SET EVALUATION ######################################

# Predict on the (properly scaled) test set
test_preds <- predict(explaining_wins_model_1, newdata = test_scaled)

# Test RMSE and R^2
test_rmse <- RMSE(test_preds, test_scaled$W)
test_r2   <- R2(test_preds, test_scaled$W)

test_rmse
test_r2

# (Optional) Quick plot: predicted vs actual (standardized scale)
tibble(
  actual = test_scaled$W,
  predicted = test_preds
) %>%
  ggplot(aes(actual, predicted)) +
  geom_point(size = 3) +
  geom_smooth(method = lm) +
  labs(title = "Test Set: Predicted vs Actual Wins (Standardized)")

sessionInfo()


# CLEAN UP #################################################

# rm(list = ls())
# p_unload(all)
# graphics.off()
# cat("\014")

#-----------------#
## END OF PROGRAM ##
#-----------------#
