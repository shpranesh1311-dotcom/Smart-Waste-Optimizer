# =====================================================================
# Script: model_loader.R
# Description: Loads the pre-trained ML models into the environment.
# =====================================================================

library(caret)
library(randomForest)
library(gbm)

cat("Loading Machine Learning Models...\n")

load_model_safe <- function(path) {
  tryCatch({
    if (!file.exists(path)) {
      stop(sprintf("Model file not found: %s", path))
    }
    model <- readRDS(path)
    return(model)
  }, error = function(e) {
    cat(sprintf("ERROR loading model %s: %s\n", path, e$message))
    return(NULL)
  })
}

# Load Models
global_class_model <<- load_model_safe("Models/Random_Forest.rds")
global_reg_model <<- load_model_safe("Models/Random_Forest_Regressor.rds")

if (is.null(global_class_model) || is.null(global_reg_model)) {
  cat("WARNING: One or more models failed to load. The prediction API may not work.\n")
} else {
  cat("Models loaded successfully.\n")
}
