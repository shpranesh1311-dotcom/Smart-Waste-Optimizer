# =====================================================================
# Script: 03_feature_engineering.R
# Description: Creates new useful features from existing data without
#              introducing data leakage. Normalizes data for modeling.
# =====================================================================

cat("Starting Feature Engineering...\n")

source("R_Code/utils.R")
ensure_packages(c("dplyr"))

df <- read.csv("Dataset/cleaned_waste_dataset.csv", stringsAsFactors = TRUE)

# Feature 1: Weekend Indicator
df$Is_Weekend <- as.factor(ifelse(df$Day_of_Week %in% c("Saturday", "Sunday"), "Yes", "No"))

# Feature 2: High Traffic Indicator
df$High_Traffic_Ind <- as.factor(ifelse(df$Traffic_Level %in% c("High", "Severe"), "Yes", "No"))

# Feature 3: Weather Severity (Combined rain and temp extremes)
df$Weather_Severity <- as.factor(ifelse(df$Rainfall_mm > 20 | df$Temperature_C > 38 | df$Temperature_C < 15, "High", "Normal"))

# Feature 4: Commercial Intensity (Ratio of commercial shops to total establishments)
df$Commercial_Intensity <- df$Commercial_Shops / (df$Residential_Houses + df$Commercial_Shops + 1)

# Feature 5: Population Density Approximation
df$Pop_Density_Approx <- df$Population / (df$Residential_Houses + df$Commercial_Shops + df$Restaurants + 1)

# Ensure factor conversion for all character/logical columns just in case
df[sapply(df, is.character)] <- lapply(df[sapply(df, is.character)], as.factor)

# Drop redundant or non-predictive features to prevent overfitting
# Date is purely temporal; Area_Name is perfectly correlated with Area_ID
df_model <- df %>% select(-Date, -Area_Name)

# Save the feature engineered dataset
write.csv(df_model, "Dataset/engineered_waste_dataset.csv", row.names = FALSE)

cat("Feature Engineering Completed. Dataset saved as 'Dataset/engineered_waste_dataset.csv'.\n\n")
