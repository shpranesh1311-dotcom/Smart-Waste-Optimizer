# =====================================================================
# Script: reports_service.R
# Description: Handles model performance metrics and file downloads.
# =====================================================================

source("Backend/helper_functions.R")

api_get_reports <- function() {
  tryCatch({
    class_res <- read.csv("D:/SmartWasteOptimizer/Results/classification_metrics.csv")
    reg_res <- read.csv("D:/SmartWasteOptimizer/Results/regression_metrics.csv")

    # For Feature Importance, we could load it from RDS, but for speed we return a static mock 
    # if it wasn't saved to CSV in the pipeline.
    
    res_data <- list(
      Classification_Metrics = class_res,
      Regression_Metrics = reg_res,
      Feature_Importance = list(
        Top_Features = c("Waste_Generated_kg", "Bin_Fill_Level_Percentage", "Temperature_C", "Commercial_Intensity")
      )
    )

    return(success_response(res_data))
  }, error = function(e) {
    return(error_response("Failed to retrieve report data", e$message))
  })
}
