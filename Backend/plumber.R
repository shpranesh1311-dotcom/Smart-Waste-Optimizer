# =====================================================================
# Script: plumber.R
# Description: Main API Router for the Smart Waste Optimizer Backend.
# =====================================================================

setwd("d:/SmartWasteOptimizer")

source("Backend/api_config.R")
source("Backend/model_loader.R")
source("Backend/prediction_service.R")
source("Backend/dashboard_service.R")
source("Backend/statistics_service.R")
source("Backend/reports_service.R")

library(dplyr)
library(jsonlite)
#* @filter cors
function(req, res) {
  res$setHeader("Access-Control-Allow-Origin", "*")
  res$setHeader("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
  res$setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization")

  if (req$REQUEST_METHOD == "OPTIONS") {
    res$status <- 200
    return(list())
  }

  plumber::forward()
}

#* @apiTitle Smart Waste Collection Optimizer API
#* @apiDescription REST API for predicting waste generation and collection requirements using pre-trained ML models.

#* Root Welcome
#* @get /
#* @serializer html
function(res) {
  "<html><body>
    <h1>Smart Waste API is Running! 🚀</h1>
    <p>Please visit <a href='/__docs__/'>/__docs__/</a> for the interactive API documentation.</p>
  </body></html>"
}

#* Health Check
#* @get /api/health
function() {
  success_response(list(status = "UP", message = "Backend is running and healthy."))
}

#* Mock Login Endpoint
#* @post /api/login
#* @param username The username
#* @param password The password
function(req, res, username, password) {
  if (is.null(username) || is.null(password)) {
    res$status <- 400
    return(error_response("Missing credentials"))
  }

  if (username == "admin" && password == "password") {
    return(success_response(list(token = "mock_jwt_token_12345", role = "admin")))
  } else {
    res$status <- 401
    return(error_response("Invalid credentials"))
  }
}

#* Get Dashboard Aggregates
#* @get /api/dashboard
function() {
  api_get_dashboard()
}

#* Get Statistics and Chart Data
#* @get /api/statistics
function() {
  api_get_statistics()
}

#* Get Area Management Data
#* @get /api/areas
#* Get Area Management Data
#* @get /api/areas
function() {
  tryCatch(
    {
      df <- read.csv("D:/SmartWasteOptimizer/Dataset/engineered_waste_dataset.csv")

      # Area ID to Area Name mapping
      area_names <- c(
        "A001" = "Gandhipuram",
        "A002" = "Peelamedu",
        "A003" = "Singanallur",
        "A004" = "Saibaba Colony",
        "A005" = "RS Puram",
        "A006" = "Saravanampatti",
        "A007" = "Vadavalli",
        "A008" = "Kuniyamuthur",
        "A009" = "Podanur",
        "A010" = "Ukkadam"
      )

      areas_data <- df %>%
        group_by(Area_ID, Area_Type, Population) %>%
        summarise(
          Houses = first(Residential_Houses),
          Shops = first(Commercial_Shops),
          Restaurants = first(Restaurants),
          Avg_Waste_Generated = mean(Waste_Generated_kg),
          Avg_Bin_Fill = mean(Bin_Fill_Level_Percentage),
          High_Traffic = first(Traffic_Level),
          Collection_Required_Count = sum(Collection_Required == "Yes"),
          .groups = "drop"
        ) %>%
        mutate(
          Area_Name = unname(area_names[Area_ID]),
          Status = case_when(
            Avg_Bin_Fill >= 80 ~ "High",
            Avg_Bin_Fill >= 60 ~ "Moderate",
            TRUE ~ "Low"
          )
        ) %>%
        select(
          Area_ID,
          Area_Name,
          Area_Type,
          Population,
          Houses,
          Shops,
          Restaurants,
          Avg_Waste_Generated,
          Avg_Bin_Fill,
          Status,
          High_Traffic,
          Collection_Required_Count
        )

      return(success_response(areas_data))
    },
    error = function(e) {
      return(error_response("Failed to retrieve areas", e$message))
    }
  )
}

#* Get Bin Monitoring Data
#* @get /api/bins
function() {
  tryCatch(
    {
      df <- read.csv("D:/SmartWasteOptimizer/Dataset/engineered_waste_dataset.csv")

      # Get the latest state of bins per area (mocking latest snapshot by taking distinct areas)
      bins_data <- df %>%
        select(Area_ID, Bin_Capacity_kg, Bin_Fill_Level_Percentage, Collection_Required, Collection_Last_Day) %>%
        group_by(Area_ID) %>%
        slice(1) %>% # take first record as mock current state
        mutate(
          Status = ifelse(Bin_Fill_Level_Percentage >= 80, "Critical",
            ifelse(Bin_Fill_Level_Percentage >= 60, "Warning", "Normal")
          ),
          Overflow_Warning = ifelse(Bin_Fill_Level_Percentage >= 80, "Yes", "No")
        )

      return(success_response(bins_data))
    },
    error = function(e) {
      return(error_response("Failed to retrieve bins", e$message))
    }
  )
}

#* Predict Waste and Collection
#* @post /api/predict
#* @parser json
#* @param area_name Name of the area (e.g., "Gandhipuram Commercial")
#* @param temperature Temperature in Celsius (e.g., 32.5)
#* @param rainfall Rainfall in mm (e.g., 0)
#* @param traffic Traffic Level (Low, Moderate, High, Severe)
#* @param holiday Is it a holiday? (Yes/No)
#* @param festival Is it a festival? (Yes/No)
function(res, req, area_name = "Gandhipuram Commercial", temperature = 32.5, rainfall = 0, traffic = "Moderate", holiday = "No", festival = "No") {
  body <- list(
    area_name = area_name,
    temperature = as.numeric(temperature),
    rainfall = as.numeric(rainfall),
    traffic = traffic,
    holiday = holiday,
    festival = festival
  )

  result <- api_predict(body)
  if (result$status == "error") res$status <- 500

  return(result)
}

#* Get Reports and ML Metrics
#* @get /api/reports
function() {
  api_get_reports()
}

#* Get all ML Models
#* @get /api/models
function() {
  api_get_reports() # Returns the same metrics
}

#* Download CSV Reports (Sample Prediction)
#* @get /api/reports/download
#* @serializer contentType list(type="text/csv")
function(res) {
  if (file.exists("Results/sample_predictions.csv")) {
    res$setHeader("Content-Disposition", "attachment; filename=sample_predictions.csv")
    return(readLines("Results/sample_predictions.csv"))
  } else {
    res$status <- 404
    return("File not found")
  }
}
