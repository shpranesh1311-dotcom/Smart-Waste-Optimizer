# =====================================================================
# Script: main.R
# Description: Master execution script for the Smart Waste Collection
#              Optimizer project. Runs the entire pipeline sequentially.
# =====================================================================

cat("\n=======================================================\n")
cat(" AI-BASED SMART WASTE COLLECTION OPTIMIZER (ML in R) \n")
cat("=======================================================\n\n")

# Assumes working directory is the project root folder (SmartWasteOptimizer)

cat("Step 1: Loading Dataset and Preprocessing...\n")
source("R_Code/01_data_preprocessing.R")

cat("Step 2: Running Exploratory Data Analysis (EDA)...\n")
source("R_Code/02_exploratory_data_analysis.R")

cat("Step 3: Performing Feature Engineering...\n")
source("R_Code/03_feature_engineering.R")

cat("Step 4: Training Classification Models...\n")
source("R_Code/04_classification_models.R")

cat("Step 5: Training Regression Models...\n")
source("R_Code/05_regression_models.R")

cat("Step 6: Comparing Models & Extracting Feature Importance...\n")
source("R_Code/06_model_comparison.R")

cat("Step 7: Generating Predictions for New Scenarios...\n")
source("R_Code/07_prediction.R")

cat("=======================================================\n")
cat(" Project Completed Successfully! \n")
cat(" Check 'Graphs/', 'Models/', and 'Results/' for outputs.\n")
cat("=======================================================\n")
