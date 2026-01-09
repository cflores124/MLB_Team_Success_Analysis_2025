# MLB Team Success Analysis: Wins, Run Production, Run Prevention, and Playoffs (2006–2021)

## Overview
This project analyzes which team-level performance metrics are most strongly associated with success in Major League Baseball. Using team-level data from **Baseball-Reference** spanning the 2006–2021 seasons (excluding 2020), the analysis examines how offensive, pitching, and defensive statistics explain variation in wins, runs scored, runs allowed, and playoff qualification.

The primary objectives are:
- To identify which team statistics best explain regular-season wins
- To model how offensive metrics drive run production
- To model how pitching and defensive metrics influence run prevention
- To evaluate whether key performance metrics can predict postseason qualification

The analysis combines multiple linear regression models, decision tree classification, and two-sample t-tests, supported by exploratory visualizations and contextual trend analysis.

---

## Data
- **Source:** Baseball-Reference (team standard & advanced statistics)
- **Time Frame:** 2006–2021 (2020 excluded due to shortened season)
- **Granularity:** Team-season level
- **Sample Size:** 450 team-season observations

### Performance Categories
- **Offensive Metrics:** OPS, HR, BA, BB%, GB%, FB%
- **Pitching Metrics:** WHIP, SV, HRA, SO%, BB%
- **Defensive Metrics:** Defensive Efficiency (DefEff), Putouts (PO), Double Plays (DP)
- **Outcome Variables:** Wins, Runs Scored, Runs Allowed, Playoff Qualification

---

## Methodology

### Data Processing
1. Raw team-level datasets collected from Baseball-Reference.
2. Data staged through a multi-step Excel pipeline to preserve reproducibility:
   - Raw → Clean → Prepped → Year-Aligned → Final dataset
3. Offensive, defensive, and standings data merged at the team-season level.
4. 2020 season excluded to maintain comparability across full seasons.
5. Final dataset imported into R for modeling and analysis.

---

### Statistical Analysis

#### Multiple Linear Regression
- **Wins Model:** Identifies which team performance metrics explain regular-season wins
- **Runs Scored Model:** Evaluates how offensive statistics drive run production
- **Runs Allowed Model:** Examines how pitching and defensive metrics contribute to run prevention
- **Model Evaluation:** Training/testing split (70/30), cross-validation, R², RMSE, MAE

#### Decision Tree Classification
- **Objective:** Predict postseason qualification (Yes / No)
- **Method:** Recursive partitioning with cross-validation
- **Key Predictors:** WHIP and OPS emerged as primary decision variables

#### Two-Sample t-Tests (Excel)
- **Focus Metric:** WHIP
- **Purpose:** Evaluate changes in league-wide pitching efficiency across eras
- **Comparisons:** Multi-period and season-to-season analyses
- **Supporting Visuals:** Line charts tracking WHIP trends over time

---

## Visualizations
- **Scatterplot Matrices:** Explore relationships and multicollinearity among predictors
- **Decision Tree Plot:** Visual interpretation of playoff classification logic
- **Line Charts:** League-wide, best-team, and World Series winner WHIP trends

These visuals support model interpretation and provide context beyond summary statistics.

---

## Key Findings
- **Wins:** OPS, WHIP, HR, and Putouts are the strongest predictors of team success
- **Playoffs:** Teams with WHIP < 1.30 and OPS > 0.71 are significantly more likely to qualify
- **Runs Scored:** Driven primarily by HR, BA, and BB%
- **Runs Allowed:** Strongly influenced by HRA, WHIP-related metrics, and defensive outcomes
- **League Trend:** WHIP has declined over time, indicating improved pitching efficiency

---

## Repository Structure
```text
MLB_Team_Success_Analysis_2025/
├── data/
│   ├── 01_mlb_team_stats_raw_2006_2021.xlsx
│   ├── 02_mlb_team_stats_clean_2006_2021.xlsx
│   ├── 03_mlb_team_stats_prepped_2006_2021.xlsx
│   ├── 04_mlb_team_stats_by_year_2006_2021.xlsx
│   ├── 05_mlb_team_stats_final_2006_2021.xlsx
│   └── 06_mlb_whip_ttests_2006_2021.xlsx
├── R_scripts/
│   ├── 01_team_wins_regression.R
│   ├── 02_playoff_decision_tree.R
│   ├── 03_runs_scored_regression.R
│   └── 04_runs_allowed_regression.R
├── report/
│   └── MLB_Team_Success_Analysis_2006_2021.pdf
└── README.md
