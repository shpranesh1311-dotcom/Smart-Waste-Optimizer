# =====================================================================
# Script: 07_prediction.R
# Description: Demonstrates inference using the best saved models on
#              new synthetic sample data.
# =====================================================================

cat("Starting Prediction Routine...\n")

source("R_Code/utils.R")
ensure_packages(c("caret", "randomForest", "gbm"))

# Load Best Models 
cat("Loading best pre-trained models...\n")
class_model <- readRDS("Models/Random_Forest.rds")
reg_model <- readRDS("Models/Random_Forest_Regressor.rds") 

# Load a small sample from the dataset to construct realistic new rows
df <- read.csv("Dataset/engineered_waste_dataset.csv", stringsAsFactors = TRUE)

# Create 2 synthetic test scenarios (New area information, weather, etc)
new_data <- data.frame(
  Day_of_Week = as.factor(c("Sunday", "Wednesday")),
  Month = as.factor(c("May", "July")),
  Season = as.factor(c("Summer", "Monsoon")),
  Area_ID = as.factor(c("A001", "A004")),
  Area_Type = as.factor(c("Commercial", "Residential")),
  Population = c(45000, 60000),
  Residential_Houses = c(2000, 10000),
  Commercial_Shops = c(800, 150),
  Restaurants = c(120, 50),
  Markets = c(4, 2),
  Schools = c(5, 8),
  Hospitals = c(3, 4),
  Tourist_Footfall = c(950, 150),
  Waste_Type = as.factor(c("Mixed", "Organic")),
  Temperature_C = c(38.5, 25.0),
  Humidity_Percentage = c(45.0, 85.0),
  Rainfall_mm = c(0.0, 35.0),
  Holiday = as.factor(c("Yes", "No")),
  Festival = as.factor(c("No", "No")),
  Special_Event = as.factor(c("Yes", "No")),
  Collection_Last_Day = c(3, 1),
  Bin_Capacity_kg = c(8000, 8000),
  Bin_Fill_Level_Percentage = c(85.5, 45.0),
  Traffic_Level = as.factor(c("Severe", "Low")),
  
  # Engineered Features
  Is_Weekend = as.factor(c("Yes", "No")),
  High_Traffic_Ind = as.factor(c("Yes", "No")),
  Weather_Severity = as.factor(c("High", "High")),
  Commercial_Intensity = c(800/(2000+800+1), 150/(10000+150+1)),
  Pop_Density_Approx = c(45000/(2000+800+120+1), 60000/(10000+150+50+1))
)

# Ensure factor levels match exactly
for (col in names(new_data)) {
  if(is.factor(new_data[[col]]) && col %in% names(df)) {
    levels(new_data[[col]]) <- levels(df[[col]])
  }
}

# Run Predictions
cat("\nRunning Predictions on New Synthetic Data Scenarios...\n")

# 1. Predict Waste_Generated_kg
predicted_waste <- predict(reg_model, newdata = new_data)

# 2. Add the predicted waste to new_data, as the classification model expects it as a feature
new_data$Waste_Generated_kg <- predicted_waste

# 3. Predict Collection_Required
predicted_collection <- predict(class_model, newdata = new_data)

# Format the final output
new_data$Predicted_Waste_Generated_kg <- round(predicted_waste, 2)
new_data$Predicted_Collection_Required <- predicted_collection

# Output results
res_output <- new_data[, c("Area_ID", "Area_Type", "Holiday", "Rainfall_mm", 
                           "Predicted_Waste_Generated_kg", "Predicted_Collection_Required")]
print(res_output)

write.csv(res_output, "Results/sample_predictions.csv", row.names = FALSE)
cat("Predictions saved to 'Results/sample_predictions.csv'.\n\n")
