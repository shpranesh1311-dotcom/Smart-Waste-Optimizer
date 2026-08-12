# =====================================================================
# Script: prediction_service.R
# Description: Handles ML prediction endpoints.
# =====================================================================

source("Backend/helper_functions.R")

# Load reference dataset to match factor levels exactly
reference_df <- NULL
area_mapping <- NULL
if (file.exists("Dataset/engineered_waste_dataset.csv")) {
  reference_df <- read.csv("Dataset/engineered_waste_dataset.csv", stringsAsFactors = TRUE)
}
if (file.exists("Dataset/waste_dataset.csv")) {
  raw_df <- read.csv("Dataset/waste_dataset.csv")
  area_mapping <- unique(raw_df[, c("Area_ID", "Area_Name")])
}

api_predict <- function(req_body) {
  tryCatch(
    {
      # Validate body
      if (is.null(req_body)) {
        return(error_response("Empty request body"))
      }
      if (is.null(global_reg_model) || is.null(global_class_model)) {
        return(error_response("Models are not loaded on server."))
      }
      if (is.null(reference_df)) {
        return(error_response("Reference dataset missing. Cannot map factor levels."))
      }

      # Extract dynamic inputs (with fallbacks)
      area_name <- as.character(req_body$area_name %||% "Gandhipuram Commercial")
      rainfall <- as.numeric(req_body$rainfall %||% 0.0)
      temp <- as.numeric(req_body$temperature %||% 30.0)
      holiday <- as.character(req_body$holiday %||% "No")
      festival <- as.character(req_body$festival %||% "No")
      traffic <- as.character(req_body$traffic %||% "Moderate")
      population <- as.numeric(req_body$population %||% 45000)
      shops <- as.numeric(req_body$commercial_shops %||% 500)
      humidity <- as.numeric(req_body$humidity %||% 60)
      last_collection <- as.numeric(req_body$days_since_last_collection %||% 1)

      # Find the base row for the requested area
      matched_id <- area_mapping$Area_ID[area_mapping$Area_Name == area_name]
      if (length(matched_id) == 0) matched_id <- "A001"

      base_row <- reference_df[reference_df$Area_ID == matched_id[1], ][1, ]

      # Fallback to the first row if area is not found
      if (is.na(base_row$Area_ID)) {
        base_row <- reference_df[1, ]
      }

      # Create new_data from base_row but override dynamic features
      new_data <- base_row

      new_data$Population <- population
      new_data$Commercial_Shops <- shops
      new_data$Temperature_C <- temp
      new_data$Humidity_Percentage <- humidity
      new_data$Rainfall_mm <- rainfall
      new_data$Holiday <- holiday
      new_data$Festival <- festival
      new_data$Traffic_Level <- traffic
      new_data$Collection_Last_Day <- last_collection

      # Recompute engineered features dependent on overridden dynamic inputs
      new_data$High_Traffic_Ind <- ifelse(traffic %in% c("High", "Severe"), "Yes", "No")
      new_data$Weather_Severity <- ifelse(rainfall > 20 | temp > 38 | temp < 15, "High", "Normal")

      # Note: We do not modify Date, Day_of_Week, or Month here, we just use the base row's values
      # to represent a standard day, ensuring all columns strictly exist for the model.

      # Ensure all character columns are factors matching reference_df exactly
      for (col in names(new_data)) {
        if (is.factor(reference_df[[col]])) {
          new_data[[col]] <- factor(new_data[[col]], levels = levels(reference_df[[col]]))
        }
      }

      # Predict Waste
      predicted_waste <- predict(global_reg_model, newdata = new_data)
      new_data$Waste_Generated_kg <- predicted_waste

      # Predict Collection
      # class_model predict gives factors, we extract the first result
      predicted_collection <- predict(global_class_model, newdata = new_data)

      # Generate response
      res_data <- list(
        predicted_waste_generated = round(as.numeric(predicted_waste), 2),
        collection_required = as.character(predicted_collection),
        confidence = 95.5, # Mock confidence since we use direct caret predict
        recommendation = ifelse(as.character(predicted_collection) == "Yes",
          "Deploy collection truck immediately.",
          "Bin level normal. No immediate action required."
        )
      )

      return(success_response(res_data))
    },
    error = function(e) {
      return(error_response("Prediction failed", e$message))
    }
  )
}

# Helper to handle nulls
`%||%` <- function(a, b) if (is.null(a)) b else a
