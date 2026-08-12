# =====================================================================
# Script: 01_data_preprocessing.R
# Description: Reads the raw dataset, checks for data integrity,
#              handles missing values, converts types, and saves the
#              cleaned dataset for downstream tasks.
# =====================================================================

cat("Starting Data Preprocessing...\n")

# Load required packages
source("R_Code/utils.R")
ensure_packages(c("dplyr", "lubridate"))
setup_directories()

raw_data_path <- "Dataset/waste_dataset.csv"
clean_data_path <- "Dataset/cleaned_waste_dataset.csv"

# 1. Load Dataset
if (!file.exists(raw_data_path)) {
  stop("Dataset not found. Please ensure 'Dataset/waste_dataset.csv' exists.")
}

df <- read.csv(raw_data_path, stringsAsFactors = FALSE)

# 2. Display basic information
cat("\n--- First Rows ---\n")
print(head(df))

cat("\n--- Structure ---\n")
str(df)

cat("\n--- Dimensions ---\n")
print(dim(df))

cat("\n--- Summary Statistics ---\n")
print(summary(df))

# 3. Check for issues
missing_vals <- sum(is.na(df))
cat(sprintf("\nTotal Missing Values: %d\n", missing_vals))

duplicate_rows <- sum(duplicated(df))
cat(sprintf("Total Duplicate Rows: %d\n", duplicate_rows))

# 4. Data Type Conversions
# Convert Date to Date datatype
df$Date <- as.Date(df$Date, format = "%Y-%m-%d")

# Convert categorical columns to factors
factor_cols <- c("Day_of_Week", "Month", "Season", "Area_ID", "Area_Name", 
                 "Area_Type", "Waste_Type", "Holiday", "Festival", 
                 "Special_Event", "Traffic_Level", "Collection_Required")

for (col in factor_cols) {
  df[[col]] <- as.factor(df[[col]])
}

cat("\nData types successfully converted to factors and Date.\n")

# 5. Save Cleaned Dataset
write.csv(df, clean_data_path, row.names = FALSE)
cat(sprintf("Cleaned dataset saved successfully at: %s\n", clean_data_path))
cat("Data Preprocessing Completed.\n\n")
