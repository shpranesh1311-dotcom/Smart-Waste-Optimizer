# =====================================================================
# Script: dashboard_service.R
# Description: Handles data aggregation for the dashboard.
# =====================================================================

source("Backend/helper_functions.R")
library(dplyr)

api_get_dashboard <- function() {
  tryCatch({
    df <- read.csv("D:/SmartWasteOptimizer/Dataset/engineered_waste_dataset.csv")
    class_res <- read.csv("D:/SmartWasteOptimizer/Results/classification_metrics.csv")
    reg_res <- read.csv("D:/SmartWasteOptimizer/Results/regression_metrics.csv")

    total_areas <- length(unique(df$Area_ID))
    total_population <- sum(df$Population[!duplicated(df$Area_ID)])
    waste_today <- sum(df$Waste_Generated_kg) / nrow(df) * total_areas * 1.5 # Mocking "today" scaling
    
    # Overflowing bins proxy (Bin_Fill_Level > 80)
    overflow_bins <- nrow(df %>% filter(Bin_Fill_Level_Percentage > 80))
    collection_req <- nrow(df %>% filter(Collection_Required == "Yes"))

    # Best Models
    best_class <- class_res %>% arrange(desc(AUC)) %>% slice(1)
    best_reg <- reg_res %>% arrange(RMSE) %>% slice(1)

    res_data <- list(
      Total_Areas = total_areas,
      Total_Population = total_population,
      Waste_Generated_Today = round(waste_today, 2),
      Collection_Required_Today = round(collection_req / 10), # Scaling down for realistic daily view
      Overflowing_Bins = round(overflow_bins / 10),
      Best_Classification_Model = best_class$Model,
      Prediction_Accuracy = best_class$Accuracy,
      Best_Regression_Model = best_reg$Model
    )

    return(success_response(res_data))
  }, error = function(e) {
    return(error_response("Failed to retrieve dashboard data", e$message))
  })
}
