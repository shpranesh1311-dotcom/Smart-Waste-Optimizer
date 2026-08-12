# =====================================================================
# Script: statistics_service.R
# Description: Handles chart and statistics aggregation.
# =====================================================================

source("Backend/helper_functions.R")
library(dplyr)

api_get_statistics <- function() {
  tryCatch(
    {
      df <- read.csv("D:/SmartWasteOptimizer/Dataset/engineered_waste_dataset.csv")

      # Waste by Month
      waste_by_month <- df %>%
        group_by(Month) %>%
        summarise(Total_Waste = sum(Waste_Generated_kg)) %>%
        arrange(match(Month, month.name))

      # Waste by Season
      waste_by_season <- df %>%
        group_by(Season) %>%
        summarise(Total_Waste = sum(Waste_Generated_kg))

      # Waste by Area
      waste_by_area <- df %>%
        group_by(Area_ID) %>%
        summarise(Avg_Waste = mean(Waste_Generated_kg))

      # Waste Type Dist
      waste_by_type <- df %>%
        group_by(Waste_Type) %>%
        summarise(Count = n())
      # Temperature vs Waste
      temp_vs_waste <- df %>%
        select(Temperature_C, Waste_Generated_kg)

      # Rainfall vs Waste
      rain_vs_waste <- df %>%
        select(Rainfall_mm, Waste_Generated_kg)

      res_data <- list(
        WasteByMonth = as.list(waste_by_month),
        WasteBySeason = as.list(waste_by_season),
        WasteByArea = as.list(waste_by_area),
        WasteByType = as.list(waste_by_type),
        TempVsWaste = as.list(temp_vs_waste),
        RainVsWaste = as.list(rain_vs_waste)
      )

      return(success_response(res_data))
    },
    error = function(e) {
      return(error_response("Failed to retrieve statistics", e$message))
    }
  )
}
